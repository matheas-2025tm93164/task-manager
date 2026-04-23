import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/entities/task_item.dart';
import '../infrastructure/parse/parse_auth_repository.dart';
import '../infrastructure/parse/parse_task_repository.dart';
import 'app_auth.dart';

final appAuthStateProvider = Provider<AppAuthState>(
  (ref) => throw UnimplementedError('Override in ProviderScope or main'),
  name: 'appAuthState',
);

final authRepositoryProvider = Provider(
  (ref) => ParseAuthRepository(),
  name: 'authRepository',
);

final taskRepositoryProvider = Provider(
  (ref) => ParseTaskRepository(),
  name: 'taskRepository',
);

/// Live task list: closes LiveQuery when the provider is disposed.
final taskListStreamProvider = StreamProvider.autoDispose<List<TaskItem>>(
  (ref) {
    final repo = ref.read(taskRepositoryProvider);
    final stream = repo.watchTasks();
    ref.onDispose(repo.closeWatch);
    return stream;
  },
  name: 'taskList',
);
