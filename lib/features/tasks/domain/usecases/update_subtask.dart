import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../entities/task.dart';
import '../repositories/task_repository.dart';

class UpdateSubtaskParams extends Equatable {
  const UpdateSubtaskParams({
    required this.taskId,
    required this.subtaskId,
    this.isDone,
    this.title,
  });

  final String taskId;
  final String subtaskId;
  final bool? isDone;
  final String? title;

  @override
  List<Object?> get props => [taskId, subtaskId, isDone, title];
}

class UpdateSubtask implements UseCase<TaskEntity, UpdateSubtaskParams> {
  const UpdateSubtask(this._repository);

  final TaskRepository _repository;

  @override
  Future<Result<TaskEntity>> call(UpdateSubtaskParams params) async {
    if (params.title != null && params.title!.trim().isEmpty) {
      return const ResultFailure(
        ValidationFailure('Subtask title cannot be empty.'),
      );
    }

    final existingResult = await _repository.getTaskById(params.taskId);
    return existingResult.fold(
      onFailure: ResultFailure.new,
      onSuccess: (task) {
        final updatedSubtasks = task.subtasks.map((s) {
          if (s.id != params.subtaskId) return s;
          return s.copyWith(
            isDone: params.isDone ?? s.isDone,
            title: params.title?.trim() ?? s.title,
          );
        }).toList();

        final updated = task.copyWith(
          subtasks: updatedSubtasks,
          updatedAt: DateTimeUtils.today(),
        );
        return _repository.updateTask(updated);
      },
    );
  }
}
