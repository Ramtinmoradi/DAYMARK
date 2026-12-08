import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/task_repository.dart';

class DeleteTaskParams extends Equatable {
  const DeleteTaskParams({required this.taskId});

  final String taskId;

  @override
  List<Object?> get props => [taskId];
}

class DeleteTask implements UseCase<void, DeleteTaskParams> {
  const DeleteTask(this._repository);

  final TaskRepository _repository;

  @override
  Future<Result<void>> call(DeleteTaskParams params) async {
    if (params.taskId.trim().isEmpty) {
      return const ResultFailure(TaskNotFoundFailure());
    }
    return _repository.deleteTask(params.taskId);
  }
}
