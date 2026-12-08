import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/task.dart';
import '../repositories/task_repository.dart';

class GetTaskByIdParams extends Equatable {
  const GetTaskByIdParams({required this.taskId});

  final String taskId;

  @override
  List<Object?> get props => [taskId];
}

class GetTaskById implements UseCase<TaskEntity, GetTaskByIdParams> {
  const GetTaskById(this._repository);

  final TaskRepository _repository;

  @override
  Future<Result<TaskEntity>> call(GetTaskByIdParams params) async {
    if (params.taskId.trim().isEmpty) {
      return const ResultFailure(TaskNotFoundFailure());
    }
    return _repository.getTaskById(params.taskId);
  }
}
