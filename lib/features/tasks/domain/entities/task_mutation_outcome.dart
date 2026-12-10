import '../../../../core/error/failures.dart';
import '../../../reminders/domain/entities/reminder_schedule_result.dart';
import 'task.dart';

class TaskMutationOutcome {
  const TaskMutationOutcome({
    this.task,
    this.reminderOutcome,
    this.reminderFailure,
  });

  final TaskEntity? task;
  final ReminderScheduleOutcome? reminderOutcome;
  final Failure? reminderFailure;

  bool get hasReminderFailure => reminderFailure != null;

  TaskEntity get requiredTask =>
      task ?? (throw StateError('Task mutation did not return a task.'));
}
