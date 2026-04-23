import 'dart:async';

import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart'
    as parse_sdk;

import '../../core/constants/parse_schemas.dart'
    show Back4appClassNames, Back4appTaskField;
import '../../domain/entities/task_item.dart' show TaskItem;
import '../../domain/repositories/task_repository.dart'
    show TaskException, TaskRepository;
import 'parse_session_invalidation.dart';

class ParseTaskRepository implements TaskRepository {
  StreamController<List<TaskItem>>? _out;
  parse_sdk.Subscription<parse_sdk.ParseObject>? _live;

  parse_sdk.QueryBuilder<parse_sdk.ParseObject> _queryForUser(
    parse_sdk.ParseUser u,
  ) {
    return parse_sdk.QueryBuilder<parse_sdk.ParseObject>(
      parse_sdk.ParseObject(Back4appClassNames.task),
    )..whereEqualTo(Back4appTaskField.user, u);
  }

  TaskItem _toItem(parse_sdk.ParseObject o) {
    return TaskItem(
      id: o.objectId ?? '',
      title: o.get<String>(Back4appTaskField.title) ?? '',
      description: o.get<String>(Back4appTaskField.description) ?? '',
    );
  }

  Future<void> _emit() async {
    if (_out == null || _out!.isClosed) {
      return;
    }
    final u = await parse_sdk.ParseUser.currentUser() as parse_sdk.ParseUser?;
    if (u == null) {
      _out!.add(const <TaskItem>[]);
      return;
    }
    final res = await _queryForUser(u).query();
    if (res.success != true) {
      await ParseSessionInvalidation.onInvalidIfNeeded(res);
      if (ParseSessionInvalidation.isInvalidSessionToken(res)) {
        if (_out != null && !_out!.isClosed) {
          _out!.add(const <TaskItem>[]);
        }
        return;
      }
      _out!.addError(
        TaskException('Could not load tasks. Try again.', cause: res.error),
      );
      return;
    }
    final list = (res.results ?? <dynamic>[])
        .map((e) => _toItem(e as parse_sdk.ParseObject))
        .toList(growable: false);
    _out!.add(list);
  }

  @override
  Future<void> refreshTaskList() => _emit();

  @override
  Stream<List<TaskItem>> watchTasks() {
    _out ??= StreamController<List<TaskItem>>.broadcast();
    if (_live == null) {
      unawaited(_openLive());
    }
    return _out!.stream;
  }

  Future<void> _openLive() async {
    await _emit();
    if (_out == null || _out!.isClosed) {
      return;
    }
    final u = await parse_sdk.ParseUser.currentUser() as parse_sdk.ParseUser?;
    if (u == null) {
      return;
    }
    final qb = _queryForUser(u);
    _live =
        await parse_sdk.LiveQuery().client.subscribe<parse_sdk.ParseObject>(qb);
    for (final ev in <parse_sdk.LiveQueryEvent>[
      parse_sdk.LiveQueryEvent.create,
      parse_sdk.LiveQueryEvent.update,
      parse_sdk.LiveQueryEvent.delete,
      parse_sdk.LiveQueryEvent.enter,
      parse_sdk.LiveQueryEvent.leave,
    ]) {
      _live?.on(ev, (dynamic event) {
        unawaited(_emit());
      });
    }
  }

  @override
  Future<void> create({
    required String title,
    required String description,
  }) async {
    _validateText(title, max: 200);
    _validateText(description, max: 5000);
    final u = await parse_sdk.ParseUser.currentUser() as parse_sdk.ParseUser?;
    if (u == null) {
      throw const TaskException('You are not signed in.');
    }
    final t = parse_sdk.ParseObject(Back4appClassNames.task)
      ..set<String>(Back4appTaskField.title, title)
      ..set<String>(Back4appTaskField.description, description)
      ..set<parse_sdk.ParseObject>(Back4appTaskField.user, u);
    t.set<dynamic>(
        Back4appTaskField.acl, parse_sdk.ParseACL(owner: u).toJson());
    final res = await t.create();
    if (res.success != true) {
      await ParseSessionInvalidation.onInvalidIfNeeded(res);
      if (ParseSessionInvalidation.isInvalidSessionToken(res)) {
        throw const TaskException(
          'Session expired. Please sign in again.',
        );
      }
      throw TaskException('Task was not created.', cause: res.error);
    }
  }

  @override
  Future<void> delete(String id) async {
    if (id.isEmpty) {
      return;
    }
    final o = parse_sdk.ParseObject(Back4appClassNames.task)..objectId = id;
    final res = await o.delete();
    if (res.success != true) {
      await ParseSessionInvalidation.onInvalidIfNeeded(res);
      if (ParseSessionInvalidation.isInvalidSessionToken(res)) {
        throw const TaskException('Session expired. Please sign in again.');
      }
      throw TaskException('Task was not deleted.', cause: res.error);
    }
  }

  @override
  Future<void> update({
    required String id,
    required String title,
    required String description,
  }) async {
    if (id.isEmpty) {
      return;
    }
    _validateText(title, max: 200);
    _validateText(description, max: 5000);
    final o = parse_sdk.ParseObject(Back4appClassNames.task)
      ..objectId = id
      ..set<String>(Back4appTaskField.title, title)
      ..set<String>(Back4appTaskField.description, description);
    final res = await o.save();
    if (res.success != true) {
      await ParseSessionInvalidation.onInvalidIfNeeded(res);
      if (ParseSessionInvalidation.isInvalidSessionToken(res)) {
        throw const TaskException('Session expired. Please sign in again.');
      }
      throw TaskException('Task was not updated.', cause: res.error);
    }
  }

  @override
  Future<void> closeWatch() async {
    final s = _live;
    _live = null;
    if (s != null) {
      parse_sdk.LiveQuery().client.unSubscribe(s);
    }
    final c = _out;
    _out = null;
    if (c != null && !c.isClosed) {
      await c.close();
    }
  }

  void _validateText(String t, {required int max}) {
    final v = t.trim();
    if (v.isEmpty) {
      throw const TaskException('Title and description cannot be empty.');
    }
    if (v.length > max) {
      throw const TaskException('Text is too long.');
    }
  }
}
