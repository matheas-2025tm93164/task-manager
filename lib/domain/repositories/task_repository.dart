import '../entities/task_item.dart';

abstract class TaskRepository {
  Stream<List<TaskItem>> watchTasks();

  Future<void> create({required String title, required String description});

  Future<void> update(
      {required String id, required String title, required String description,});

  Future<void> delete(String id);

  /// Pushes a fresh list to [watchTasks] so the UI updates without waiting
  /// for a LiveQuery round trip (still used after create/update for immediacy).
  Future<void> refreshTaskList();

  Future<void> closeWatch();
}

class TaskException implements Exception {
  const TaskException(this.userMessage, {this.cause});
  final String userMessage;
  final Object? cause;
  @override
  String toString() => 'TaskException: $userMessage';
}
