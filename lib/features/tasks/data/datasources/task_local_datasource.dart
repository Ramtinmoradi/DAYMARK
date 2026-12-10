import '../models/task_model.dart';

abstract interface class TaskLocalDataSource {
  Stream<List<TaskModel>> watchAllTasks();
  Future<List<TaskModel>> getAllTasks();
  Future<TaskModel> getTaskById(String id);
  Future<TaskModel> createTask(TaskModel task);
  Future<TaskModel> updateTask(TaskModel task);
  Future<void> deleteTask(String id);
  Future<List<String>> moveProjectTasksToUnassigned(String projectId);
  Future<void> restoreTasksProject(List<String> taskIds, String projectId);
}
