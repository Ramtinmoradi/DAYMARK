import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../entities/task.dart';
import '../repositories/task_repository.dart';

class DeleteSubtaskParams extends Equatable {
  const DeleteSubtaskParams({required this.taskId, required this.subtaskId});

  final String taskId;
  final String subtaskId;

  @override
  List<Object?> get props => [taskId, subtaskId];
}

class DeleteSubtask implements UseCase<TaskEntity, DeleteSubtaskParams> {
  const DeleteSubtask(this._repository);

  final TaskRepository _repository;

  @override
  Future<Result<TaskEntity>> call(DeleteSubtaskParams params) async {
    final existingResult = await _repository.getTaskById(params.taskId);
    return existingResult.fold(
      onFailure: ResultFailure.new,
      onSuccess: (task) {
        final updatedSubtasks = task.subtasks
            .where((s) => s.id != params.subtaskId)
            .toList();
        final updated = task.copyWith(
          subtasks: updatedSubtasks,
          updatedAt: DateTimeUtils.today(),
        );
        return _repository.updateTask(updated);
      },
    );
  }
}
