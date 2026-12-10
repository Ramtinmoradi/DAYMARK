import 'package:daymark/features/reminders/domain/services/reminder_time_calculator.dart';
import 'package:daymark/features/tasks/domain/entities/task.dart';
import 'package:daymark/features/tasks/domain/enums/task_priority.dart';
import 'package:daymark/features/tasks/domain/enums/task_status.dart';
import 'package:flutter_test/flutter_test.dart';

TaskEntity _makeTask({
  String id = 't_1',
  DateTime? dueDate,
  String dueTime = '10:30 AM',
  bool reminderEnabled = true,
  int reminderOffsetMinutes = 30,
  TaskStatus status = TaskStatus.active,
}) {
  final d = dueDate ?? DateTime(2026, 12, 15);
  return TaskEntity(
    id: id,
    title: 'Task $id',
    description: '',
    projectId: null,
    priority: TaskPriority.high,
    status: status,
    dueDate: d,
    dueTime: dueTime,
    reminderEnabled: reminderEnabled,
    reminderOffsetMinutes: reminderOffsetMinutes,
    createdAt: DateTime(2026, 12, 10),
    updatedAt: DateTime(2026, 12, 10),
    subtasks: const [],
  );
}

void main() {
  group('ReminderTimeCalculator.calculate', () {
    final now = DateTime(2026, 12, 10, 9, 0);

    test('computes reminderDateTime for 0, 15, 30, 60 minute offsets', () {
      for (final offset in [0, 15, 30, 60]) {
        final task = _makeTask(reminderOffsetMinutes: offset);
        final res = ReminderTimeCalculator.calculate(task, now: now);
        expect(res.isEligible, isTrue);
        expect(
          res.computed!.reminderDateTime,
          DateTime(2026, 12, 15, 10, 30).subtract(Duration(minutes: offset)),
        );
      }
    });

    test('handles midnight rollover cleanly', () {
      final task = _makeTask(
        dueDate: DateTime(2026, 12, 15),
        dueTime: '12:15 AM',
        reminderOffsetMinutes: 30,
      );
      final res = ReminderTimeCalculator.calculate(task, now: now);
      expect(res.isEligible, isTrue);
      expect(res.computed!.reminderDateTime, DateTime(2026, 12, 14, 23, 45));
    });

    test(
      'marks completed, disabled, invalid time, and past reminders ineligible',
      () {
        expect(
          ReminderTimeCalculator.calculate(
            _makeTask(status: TaskStatus.completed),
            now: now,
          ).failureReason,
          ReminderCalculationFailureReason.taskCompleted,
        );
        expect(
          ReminderTimeCalculator.calculate(
            _makeTask(reminderEnabled: false),
            now: now,
          ).failureReason,
          ReminderCalculationFailureReason.reminderDisabled,
        );
        expect(
          ReminderTimeCalculator.calculate(
            _makeTask(dueTime: 'invalid-time'),
            now: now,
          ).failureReason,
          ReminderCalculationFailureReason.invalidDueTime,
        );
        expect(
          ReminderTimeCalculator.calculate(
            _makeTask(
              dueDate: DateTime(2026, 12, 10),
              dueTime: '9:15 AM',
              reminderOffsetMinutes: 30,
            ),
            now: now,
          ).failureReason,
          ReminderCalculationFailureReason.inPast,
        );
      },
    );
  });

  group('ReminderTimeCalculator.prioritizeUpcoming', () {
    test('caps to maxCount keeping nearest upcoming reminders', () {
      final now = DateTime(2026, 12, 10, 9, 0);
      final tasks = List.generate(
        70,
        (i) => _makeTask(
          id: 't_$i',
          dueDate: DateTime(2026, 12, 11 + (70 - i)),
          dueTime: '10:00 AM',
          reminderOffsetMinutes: 0,
        ),
      );
      final prioritized = ReminderTimeCalculator.prioritizeUpcoming(
        tasks,
        now: now,
        maxCount: 60,
      );
      expect(prioritized.length, 60);
      expect(prioritized.first.task.id, 't_69');
      expect(prioritized.last.task.id, 't_10');
    });
  });
}
