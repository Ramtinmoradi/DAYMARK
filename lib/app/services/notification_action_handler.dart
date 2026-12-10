import '../../core/error/failures.dart';
import '../../core/result/result.dart';
import '../../features/reminders/domain/entities/notification_interaction.dart';
import '../../features/reminders/domain/usecases/cancel_task_reminder.dart';
import '../../features/reminders/domain/usecases/snooze_task_reminder.dart';
import '../../features/tasks/domain/usecases/complete_task.dart';
import '../../features/tasks/domain/usecases/get_task_by_id.dart';

class NotificationActionHandler {
  const NotificationActionHandler({
    required this._getTaskById,
    required this._completeTask,
    required this._snoozeTaskReminder,
    required this._cancelTaskReminder,
  });

  final GetTaskById _getTaskById;
  final CompleteTask _completeTask;
  final SnoozeTaskReminder _snoozeTaskReminder;
  final CancelTaskReminder _cancelTaskReminder;

  Future<Result<void>> handle(
    NotificationInteraction interaction, {
    required String localeCode,
  }) async {
    if (interaction.type == NotificationInteractionType.tap) {
      return const Success(null);
    }

    final taskResult = await _getTaskById(
      GetTaskByIdParams(taskId: interaction.taskId),
    );
    if (taskResult.isFailure) {
      if (taskResult.failureOrNull is TaskNotFoundFailure) {
        return _cancelTaskReminder(
          CancelTaskReminderParams(taskId: interaction.taskId),
        );
      }
      return ResultFailure(taskResult.failureOrNull!);
    }

    final task = taskResult.valueOrNull!;
    if (task.isCompleted) {
      return _cancelTaskReminder(
        CancelTaskReminderParams(taskId: interaction.taskId),
      );
    }

    if (interaction.type == NotificationInteractionType.done) {
      final result = await _completeTask(
        CompleteTaskParams(taskId: interaction.taskId),
      );
      return result.fold(
        onFailure: ResultFailure.new,
        onSuccess: (outcome) => outcome.reminderFailure != null
            ? ResultFailure(outcome.reminderFailure!)
            : const Success(null),
      );
    }

    final result = await _snoozeTaskReminder(
      SnoozeTaskReminderParams(task: task, localeCode: localeCode),
    );
    return result.fold(
      onFailure: ResultFailure.new,
      onSuccess: (_) => const Success(null),
    );
  }
}
