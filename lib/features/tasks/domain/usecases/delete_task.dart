// ignore_for_file: prefer_initializing_formals
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../reminders/domain/usecases/cancel_task_reminder.dart';
import '../entities/task_mutation_outcome.dart';
import '../repositories/task_repository.dart';

class DeleteTaskParams extends Equatable {
  const DeleteTaskParams({required this.taskId});

  final String taskId;

  @override
  List<Object?> get props => [taskId];
}

class DeleteTask implements UseCase<TaskMutationOutcome, DeleteTaskParams> {
  const DeleteTask(this._repository, {CancelTaskReminder? cancelTaskReminder})
    : _cancelTaskReminder = cancelTaskReminder;

  final TaskRepository _repository;
  final CancelTaskReminder? _cancelTaskReminder;

  @override
  Future<Result<TaskMutationOutcome>> call(DeleteTaskParams params) async {
    if (params.taskId.trim().isEmpty) {
      return const ResultFailure(TaskNotFoundFailure());
    }
    final result = await _repository.deleteTask(params.taskId);
    if (result.isSuccess && _cancelTaskReminder != null) {
      final reminderResult = await _cancelTaskReminder(
        CancelTaskReminderParams(taskId: params.taskId),
      );
      return reminderResult.fold(
        onFailure: (failure) =>
            Success(TaskMutationOutcome(reminderFailure: failure)),
        onSuccess: (_) => const Success(TaskMutationOutcome()),
      );
    }
    return result.fold(
      onFailure: ResultFailure.new,
      onSuccess: (_) => const Success(TaskMutationOutcome()),
    );
  }
}
