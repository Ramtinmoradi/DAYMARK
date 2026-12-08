import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/task.dart';
import '../repositories/task_repository.dart';

class GetAllTasks implements UseCase<List<TaskEntity>, NoParams> {
  const GetAllTasks(this._repository);

  final TaskRepository _repository;

  @override
  Future<Result<List<TaskEntity>>> call(NoParams params) {
    return _repository.getAllTasks();
  }
}
