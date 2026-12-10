// ignore_for_file: prefer_initializing_formals
import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../reminders/domain/usecases/cancel_task_reminder.dart';
import '../entities/task_mutation_outcome.dart';
import '../enums/task_status.dart';
import '../repositories/task_repository.dart';

class CompleteTaskParams extends Equatable {
  const CompleteTaskParams({required this.taskId});

  final String taskId;

  @override
  List<Object?> get props => [taskId];
}

class CompleteTask implements UseCase<TaskMutationOutcome, CompleteTaskParams> {
  const CompleteTask(this._repository, {CancelTaskReminder? cancelTaskReminder})
    : _cancelTaskReminder = cancelTaskReminder;

  final TaskRepository _repository;
  final CancelTaskReminder? _cancelTaskReminder;

  @override
  Future<Result<TaskMutationOutcome>> call(CompleteTaskParams params) async {
    final existingResult = await _repository.getTaskById(params.taskId);
    if (existingResult.isFailure) {
      return ResultFailure(existingResult.failureOrNull!);
    }

    final task = existingResult.valueOrNull!;
    final updated = task.copyWith(
      status: TaskStatus.completed,
      updatedAt: DateTimeUtils.today(),
    );
    final updateResult = await _repository.updateTask(updated);
    if (updateResult.isSuccess && _cancelTaskReminder != null) {
      final saved = updateResult.valueOrNull!;
      final reminderResult = await _cancelTaskReminder(
        CancelTaskReminderParams(taskId: task.id),
      );
      return reminderResult.fold(
        onFailure: (failure) =>
            Success(TaskMutationOutcome(task: saved, reminderFailure: failure)),
        onSuccess: (_) => Success(TaskMutationOutcome(task: saved)),
      );
    }
    return updateResult.fold(
      onFailure: ResultFailure.new,
      onSuccess: (saved) => Success(TaskMutationOutcome(task: saved)),
    );
  }
}
