import '../../../../core/utils/date_time_utils.dart';
import '../../../tasks/domain/entities/task.dart';

class ComputedTaskReminder {
  const ComputedTaskReminder({
    required this.task,
    required this.dueDateTime,
    required this.reminderDateTime,
  });

  final TaskEntity task;
  final DateTime dueDateTime;
  final DateTime reminderDateTime;
}

enum ReminderCalculationFailureReason {
  reminderDisabled,
  taskCompleted,
  invalidDueTime,
  inPast,
}

class ReminderCalculationResult {
  const ReminderCalculationResult.eligible(this.computed)
    : failureReason = null;

  const ReminderCalculationResult.ineligible(
    ReminderCalculationFailureReason reason,
  ) : computed = null,
      failureReason = reason;

  final ComputedTaskReminder? computed;
  final ReminderCalculationFailureReason? failureReason;

  bool get isEligible => computed != null;
}

/// Pure-Dart reminder schedule calculator and iOS-limit prioritizer.
abstract final class ReminderTimeCalculator {
  static ReminderCalculationResult calculate(
    TaskEntity task, {
    DateTime? now,
  }) {
    if (task.isCompleted) {
      return const ReminderCalculationResult.ineligible(
        ReminderCalculationFailureReason.taskCompleted,
      );
    }
    if (!task.reminderEnabled) {
      return const ReminderCalculationResult.ineligible(
        ReminderCalculationFailureReason.reminderDisabled,
      );
    }

    final parsedTime = DateTimeUtils.tryParseTimeOfDay(task.dueTime);
    if (parsedTime == null) {
      return const ReminderCalculationResult.ineligible(
        ReminderCalculationFailureReason.invalidDueTime,
      );
    }

    final dueDateTime = DateTime(
      task.dueDate.year,
      task.dueDate.month,
      task.dueDate.day,
      parsedTime.hour,
      parsedTime.minute,
    );
    final offset = task.reminderOffsetMinutes < 0
        ? 0
        : task.reminderOffsetMinutes;
    final reminderDateTime = dueDateTime.subtract(Duration(minutes: offset));
    final referenceNow = now ?? DateTime.now();

    if (!reminderDateTime.isAfter(referenceNow)) {
      return const ReminderCalculationResult.ineligible(
        ReminderCalculationFailureReason.inPast,
      );
    }

    return ReminderCalculationResult.eligible(
      ComputedTaskReminder(
        task: task,
        dueDateTime: dueDateTime,
        reminderDateTime: reminderDateTime,
      ),
    );
  }

  /// Returns all eligible upcoming reminders sorted earliest-first,
  /// optionally capped to [maxCount] (e.g. for iOS 64-pending-notification limit).
  static List<ComputedTaskReminder> prioritizeUpcoming(
    List<TaskEntity> tasks, {
    DateTime? now,
    int? maxCount,
  }) {
    final referenceNow = now ?? DateTime.now();
    final eligible = <ComputedTaskReminder>[];
    for (final task in tasks) {
      final result = calculate(task, now: referenceNow);
      if (result.isEligible) {
        eligible.add(result.computed!);
      }
    }
    eligible.sort(
      (a, b) => a.reminderDateTime.compareTo(b.reminderDateTime),
    );
    if (maxCount != null && eligible.length > maxCount) {
      return eligible.take(maxCount).toList();
    }
    return eligible;
  }
}
