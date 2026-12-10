import '../../../../core/error/error_mapper.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../domain/entities/task.dart';
import '../../domain/repositories/task_repository.dart';
import '../datasources/task_local_datasource.dart';
import '../models/task_model.dart';

class TaskRepositoryImpl implements TaskRepository {
  const TaskRepositoryImpl(this._localDataSource);

  final TaskLocalDataSource _localDataSource;

  @override
  Stream<List<TaskEntity>> watchAllTasks() {
    return _localDataSource.watchAllTasks().map(
      (models) => models.map((model) => model.toEntity()).toList(),
    );
  }

  @override
  Future<Result<List<TaskEntity>>> getAllTasks() async {
    try {
      final models = await _localDataSource.getAllTasks();
      return Success(models.map((m) => m.toEntity()).toList());
    } catch (e) {
      return ResultFailure(ErrorMapper.mapExceptionToFailure(e));
    }
  }

  @override
  Future<Result<TaskEntity>> getTaskById(String id) async {
    try {
      final model = await _localDataSource.getTaskById(id);
      return Success(model.toEntity());
    } on NotFoundException {
      return const ResultFailure(TaskNotFoundFailure());
    } catch (e) {
      return ResultFailure(ErrorMapper.mapExceptionToFailure(e));
    }
  }

  @override
  Future<Result<TaskEntity>> createTask(TaskEntity task) async {
    try {
      final model = TaskModel.fromEntity(task);
      final saved = await _localDataSource.createTask(model);
      return Success(saved.toEntity());
    } catch (e) {
      return ResultFailure(ErrorMapper.mapExceptionToFailure(e));
    }
  }

  @override
  Future<Result<TaskEntity>> updateTask(TaskEntity task) async {
    try {
      final model = TaskModel.fromEntity(task);
      final updated = await _localDataSource.updateTask(model);
      return Success(updated.toEntity());
    } on NotFoundException {
      return const ResultFailure(TaskNotFoundFailure());
    } catch (e) {
      return ResultFailure(ErrorMapper.mapExceptionToFailure(e));
    }
  }

  @override
  Future<Result<void>> deleteTask(String id) async {
    try {
      await _localDataSource.deleteTask(id);
      return const Success(null);
    } on NotFoundException {
      return const ResultFailure(TaskNotFoundFailure());
    } catch (e) {
      return ResultFailure(ErrorMapper.mapExceptionToFailure(e));
    }
  }

  @override
  Future<Result<List<TaskEntity>>> getTasksByDate(DateTime date) async {
    try {
      final models = await _localDataSource.getAllTasks();
      final target = DateTimeUtils.dateOnly(date);
      final matching = models
          .map((m) => m.toEntity())
          .where((t) => DateTimeUtils.isSameDay(t.dueDate, target))
          .toList();
      return Success(matching);
    } catch (e) {
      return ResultFailure(ErrorMapper.mapExceptionToFailure(e));
    }
  }

  @override
  Future<Result<List<String>>> moveProjectTasksToUnassigned(
    String projectId,
  ) async {
    try {
      final movedIds = await _localDataSource.moveProjectTasksToUnassigned(
        projectId,
      );
      return Success(movedIds);
    } catch (e) {
      return ResultFailure(ErrorMapper.mapExceptionToFailure(e));
    }
  }

  @override
  Future<Result<void>> restoreTasksProject(
    List<String> taskIds,
    String projectId,
  ) async {
    try {
      await _localDataSource.restoreTasksProject(taskIds, projectId);
      return const Success(null);
    } catch (e) {
      return ResultFailure(ErrorMapper.mapExceptionToFailure(e));
    }
  }
}
