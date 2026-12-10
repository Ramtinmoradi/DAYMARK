import 'package:daymark/app/services/notification_action_handler.dart';
import 'package:daymark/core/error/failures.dart';
import 'package:daymark/core/result/result.dart';
import 'package:daymark/features/reminders/domain/entities/notification_interaction.dart';
import 'package:daymark/features/reminders/domain/entities/reminder_schedule_result.dart';
import 'package:daymark/features/reminders/domain/usecases/cancel_task_reminder.dart';
import 'package:daymark/features/reminders/domain/usecases/snooze_task_reminder.dart';
import 'package:daymark/features/tasks/domain/entities/task.dart';
import 'package:daymark/features/tasks/domain/entities/task_mutation_outcome.dart';
import 'package:daymark/features/tasks/domain/enums/task_priority.dart';
import 'package:daymark/features/tasks/domain/enums/task_status.dart';
import 'package:daymark/features/tasks/domain/usecases/complete_task.dart';
import 'package:daymark/features/tasks/domain/usecases/get_task_by_id.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetTaskById extends Mock implements GetTaskById {}

class _MockCompleteTask extends Mock implements CompleteTask {}

class _MockSnoozeTaskReminder extends Mock implements SnoozeTaskReminder {}

class _MockCancelTaskReminder extends Mock implements CancelTaskReminder {}

void main() {
  late _MockGetTaskById getTaskById;
  late _MockCompleteTask completeTask;
  late _MockSnoozeTaskReminder snoozeTaskReminder;
  late _MockCancelTaskReminder cancelTaskReminder;
  late NotificationActionHandler handler;

  TaskEntity makeTask({TaskStatus status = TaskStatus.active}) {
    return TaskEntity(
      id: 't_1',
      title: 'Task',
      description: '',
      projectId: null,
      priority: TaskPriority.high,
      status: status,
      dueDate: DateTime(2026, 12, 10),
      dueTime: '10:00',
      reminderEnabled: true,
      reminderOffsetMinutes: 30,
      createdAt: DateTime(2026, 12, 10),
      updatedAt: DateTime(2026, 12, 10),
      subtasks: const [],
    );
  }

  setUpAll(() {
    registerFallbackValue(const GetTaskByIdParams(taskId: 't_1'));
    registerFallbackValue(const CompleteTaskParams(taskId: 't_1'));
    registerFallbackValue(
      SnoozeTaskReminderParams(task: makeTask(), localeCode: 'en'),
    );
    registerFallbackValue(const CancelTaskReminderParams(taskId: 't_1'));
  });

  setUp(() {
    getTaskById = _MockGetTaskById();
    completeTask = _MockCompleteTask();
    snoozeTaskReminder = _MockSnoozeTaskReminder();
    cancelTaskReminder = _MockCancelTaskReminder();
    handler = NotificationActionHandler(
      getTaskById: getTaskById,
      completeTask: completeTask,
      snoozeTaskReminder: snoozeTaskReminder,
      cancelTaskReminder: cancelTaskReminder,
    );

    when(() => cancelTaskReminder(any()))
        .thenAnswer((_) async => const Success(null));
  });

  test(
    'Done reuses CompleteTask and snooze reuses SnoozeTaskReminder',
    () async {
      final task = makeTask();
      when(() => getTaskById(any())).thenAnswer((_) async => Success(task));
      when(() => completeTask(any()))
          .thenAnswer((_) async => Success(TaskMutationOutcome(task: task)));
      when(() => snoozeTaskReminder(any())).thenAnswer(
        (_) async => const Success(
          ReminderScheduleOutcome(
            taskId: 't_1',
            status: ReminderScheduleStatus.scheduled,
          ),
        ),
      );

      final done = await handler.handle(
        const NotificationInteraction(
          notificationId: 1000,
          taskId: 't_1',
          type: NotificationInteractionType.done,
        ),
        localeCode: 'en',
      );
      final snooze = await handler.handle(
        const NotificationInteraction(
          notificationId: 1000,
          taskId: 't_1',
          type: NotificationInteractionType.snooze,
        ),
        localeCode: 'en',
      );

      expect(done.isSuccess, isTrue);
      expect(snooze.isSuccess, isTrue);
      verify(() => completeTask(any())).called(1);
      verify(() => snoozeTaskReminder(any())).called(1);
    },
  );

  test('missing and completed tasks cancel stale reminders safely', () async {
    when(() => getTaskById(any()))
        .thenAnswer((_) async => const ResultFailure(TaskNotFoundFailure()));
    final missing = await handler.handle(
      const NotificationInteraction(
        notificationId: 1000,
        taskId: 't_missing',
        type: NotificationInteractionType.done,
      ),
      localeCode: 'en',
    );
    expect(missing.isSuccess, isTrue);

    when(
      () => getTaskById(any()),
    ).thenAnswer((_) async => Success(makeTask(status: TaskStatus.completed)));
    final completed = await handler.handle(
      const NotificationInteraction(
        notificationId: 1000,
        taskId: 't_1',
        type: NotificationInteractionType.snooze,
      ),
      localeCode: 'en',
    );
    expect(completed.isSuccess, isTrue);
    verify(() => cancelTaskReminder(any())).called(2);
    verifyNever(() => completeTask(any()));
    verifyNever(() => snoozeTaskReminder(any()));
  });
}
