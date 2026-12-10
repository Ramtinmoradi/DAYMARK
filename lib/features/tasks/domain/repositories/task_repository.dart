import '../../../../core/result/result.dart';
import '../entities/task.dart';

abstract interface class TaskRepository {
  Stream<List<TaskEntity>> watchAllTasks();
  Future<Result<List<TaskEntity>>> getAllTasks();
  Future<Result<TaskEntity>> getTaskById(String id);
  Future<Result<TaskEntity>> createTask(TaskEntity task);
  Future<Result<TaskEntity>> updateTask(TaskEntity task);
  Future<Result<void>> deleteTask(String id);
  Future<Result<List<TaskEntity>>> getTasksByDate(DateTime date);
  Future<Result<List<String>>> moveProjectTasksToUnassigned(String projectId);
  Future<Result<void>> restoreTasksProject(
    List<String> taskIds,
    String projectId,
  );
}
