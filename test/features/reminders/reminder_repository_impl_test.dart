import 'dart:io';

import 'package:daymark/core/result/result.dart';
import 'package:daymark/core/storage/local_storage.dart';
import 'package:daymark/core/storage/storage_keys.dart';
import 'package:daymark/features/reminders/data/datasources/local_notification_datasource.dart';
import 'package:daymark/features/reminders/data/repositories/reminder_repository_impl.dart';
import 'package:daymark/features/reminders/data/services/notification_id_generator.dart';
import 'package:daymark/features/reminders/domain/entities/reminder_permission_status.dart';
import 'package:daymark/features/reminders/domain/entities/reminder_schedule_result.dart';
import 'package:daymark/features/reminders/domain/repositories/reminder_preferences_repository.dart';
import 'package:daymark/features/tasks/domain/entities/task.dart';
import 'package:daymark/features/tasks/domain/enums/task_priority.dart';
import 'package:daymark/features/tasks/domain/enums/task_status.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:mocktail/mocktail.dart';

class _MockLocalNotificationDataSource extends Mock
    implements LocalNotificationDataSource {}

class _MockReminderPreferencesRepository extends Mock
    implements ReminderPreferencesRepository {}

void main() {
  late Directory tempDir;
  late LocalStorage storage;
  late NotificationIdGenerator idGenerator;
  late _MockLocalNotificationDataSource dataSource;
  late _MockReminderPreferencesRepository preferencesRepository;
  late ReminderRepositoryImpl repository;

  final initialNow = DateTime(2026, 12, 10, 9, 0);
  var now = initialNow;

  TaskEntity makeTask({
    String id = 't_1',
    String title = 'Submit report',
    DateTime? dueDate,
    String dueTime = '11:00',
    bool reminderEnabled = true,
    int reminderOffsetMinutes = 30,
    TaskStatus status = TaskStatus.active,
  }) {
    return TaskEntity(
      id: id,
      title: title,
      description: '',
      projectId: null,
      priority: TaskPriority.high,
      status: status,
      dueDate: dueDate ?? DateTime(2026, 12, 10),
      dueTime: dueTime,
      reminderEnabled: reminderEnabled,
      reminderOffsetMinutes: reminderOffsetMinutes,
      createdAt: initialNow,
      updatedAt: initialNow,
      subtasks: const [],
    );
  }

  setUp(() async {
    now = initialNow;
    tempDir = await Directory.systemTemp.createTemp('daymark_rem_repo_');
    Hive.init(tempDir.path);
    storage = HiveLocalStorageImpl(hive: Hive, skipFlutterInit: true);
    await storage.init();
    idGenerator = NotificationIdGenerator(storage);
    dataSource = _MockLocalNotificationDataSource();
    preferencesRepository = _MockReminderPreferencesRepository();

    when(() => dataSource.initialize()).thenAnswer((_) async {});
    when(() => dataSource.refreshLocalTimezone()).thenAnswer((_) async {});
    when(() => dataSource.isIOSPlatform).thenReturn(false);
    when(() => dataSource.getPendingNotificationIds())
        .thenAnswer((_) async => []);
    when(() => dataSource.cancelNotification(any())).thenAnswer((_) async {});
    when(
      () => dataSource.scheduleNotification(
        id: any(named: 'id'),
        title: any(named: 'title'),
        body: any(named: 'body'),
        scheduledLocalDateTime: any(named: 'scheduledLocalDateTime'),
        channelName: any(named: 'channelName'),
        channelDescription: any(named: 'channelDescription'),
        payload: any(named: 'payload'),
        actions: any(named: 'actions'),
      ),
    ).thenAnswer((_) async {});
    when(() => preferencesRepository.getSnoozeDurationMinutes())
        .thenAnswer((_) async => const Success(30));

    repository = ReminderRepositoryImpl(
      dataSource: dataSource,
      idGenerator: idGenerator,
      storage: storage,
      preferencesRepository: preferencesRepository,
      nowProvider: () => now,
    );
  });

  tearDown(() async {
    await Hive.close();
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  test(
    'syncTaskReminder schedules notification with localized channel and body',
    () async {
      when(() => dataSource.getPermissionStatus()).thenAnswer(
        (_) async => const ReminderPermissionInfo(
          state: ReminderPermissionState.granted,
          exactAlarmsGranted: true,
        ),
      );

      final result = await repository.syncTaskReminder(
        makeTask(),
        localeCode: 'fa',
      );

      expect(result.isSuccess, isTrue);
      expect(result.valueOrNull?.status, ReminderScheduleStatus.scheduled);
      expect(result.valueOrNull?.scheduledAt, DateTime(2026, 12, 10, 10, 30));

      verify(
        () => dataSource.scheduleNotification(
          id: any(named: 'id'),
          title: 'Submit report',
          body: any(named: 'body', that: contains('دقیقه تا سررسید')),
          scheduledLocalDateTime: DateTime(2026, 12, 10, 10, 30),
          channelName: 'یادآور کارها',
          channelDescription: any(named: 'channelDescription'),
          payload: 't_1',
          actions: any(named: 'actions'),
        ),
      ).called(1);
    },
  );

  test(
    'snooze persists and repeated snoozes reuse the same notification ID',
    () async {
      when(() => dataSource.getPermissionStatus()).thenAnswer(
        (_) async => const ReminderPermissionInfo(
          state: ReminderPermissionState.granted,
          exactAlarmsGranted: true,
        ),
      );

      final first = await repository.snoozeTaskReminder(
        makeTask(),
        localeCode: 'en',
      );
      expect(first.isSuccess, isTrue);
      expect(first.valueOrNull?.scheduledAt, DateTime(2026, 12, 10, 9, 30));

      now = DateTime(2026, 12, 10, 9, 5);
      final second = await repository.snoozeTaskReminder(
        makeTask(),
        localeCode: 'en',
      );
      expect(second.isSuccess, isTrue);
      expect(second.valueOrNull?.scheduledAt, DateTime(2026, 12, 10, 9, 35));

      final capturedIds = verify(
        () => dataSource.scheduleNotification(
          id: captureAny(named: 'id'),
          title: any(named: 'title'),
          body: any(named: 'body'),
          scheduledLocalDateTime: any(named: 'scheduledLocalDateTime'),
          channelName: any(named: 'channelName'),
          channelDescription: any(named: 'channelDescription'),
          payload: any(named: 'payload'),
          actions: any(named: 'actions'),
        ),
      ).captured;
      expect(capturedIds, hasLength(2));
      expect(capturedIds.first, capturedIds.last);
      expect(
        await storage.readString(
          StorageKeys.remindersBox,
          '${StorageKeys.snoozeDeadlinePrefix}t_1',
        ),
        DateTime(2026, 12, 10, 9, 35).toIso8601String(),
      );
    },
  );

  test('restart reconciliation preserves a future snooze', () async {
    when(() => dataSource.getPermissionStatus()).thenAnswer(
      (_) async => const ReminderPermissionInfo(
        state: ReminderPermissionState.granted,
        exactAlarmsGranted: true,
      ),
    );

    final snooze = await repository.snoozeTaskReminder(
      makeTask(),
      localeCode: 'en',
    );
    final notificationId = await idGenerator.getExistingId('t_1');
    expect(snooze.isSuccess, isTrue);
    expect(notificationId, isNotNull);

    repository = ReminderRepositoryImpl(
      dataSource: dataSource,
      idGenerator: NotificationIdGenerator(storage),
      storage: storage,
      preferencesRepository: preferencesRepository,
      nowProvider: () => now,
    );
    now = DateTime(2026, 12, 10, 9, 20);
    when(() => dataSource.getPendingNotificationIds())
        .thenAnswer((_) async => [notificationId!]);

    final reconcile = await repository.reconcileAllReminders([
      makeTask(),
    ], localeCode: 'en');

    expect(reconcile.isSuccess, isTrue);
    final scheduledTimes = verify(
      () => dataSource.scheduleNotification(
        id: notificationId!,
        title: any(named: 'title'),
        body: any(named: 'body'),
        scheduledLocalDateTime: captureAny(named: 'scheduledLocalDateTime'),
        channelName: any(named: 'channelName'),
        channelDescription: any(named: 'channelDescription'),
        payload: any(named: 'payload'),
        actions: any(named: 'actions'),
      ),
    ).captured;
    expect(scheduledTimes.last, DateTime(2026, 12, 10, 9, 30));
  });

  test(
    'syncTaskReminder returns permissionDenied without scheduling when denied',
    () async {
      when(() => dataSource.getPermissionStatus()).thenAnswer(
        (_) async => const ReminderPermissionInfo(
          state: ReminderPermissionState.denied,
          exactAlarmsGranted: false,
        ),
      );

      final result = await repository.syncTaskReminder(
        makeTask(),
        localeCode: 'en',
      );

      expect(result.isSuccess, isTrue);
      expect(
        result.valueOrNull?.status,
        ReminderScheduleStatus.permissionDenied,
      );
      verifyNever(
        () => dataSource.scheduleNotification(
          id: any(named: 'id'),
          title: any(named: 'title'),
          body: any(named: 'body'),
          scheduledLocalDateTime: any(named: 'scheduledLocalDateTime'),
          channelName: any(named: 'channelName'),
          channelDescription: any(named: 'channelDescription'),
          payload: any(named: 'payload'),
          actions: any(named: 'actions'),
        ),
      );
    },
  );

  test('getPermissionStatus distinguishes not requested from denied', () async {
    when(() => dataSource.getPermissionStatus()).thenAnswer(
      (_) async => const ReminderPermissionInfo(
        state: ReminderPermissionState.denied,
        exactAlarmsGranted: false,
      ),
    );

    final result = await repository.getPermissionStatus();

    expect(result.isSuccess, isTrue);
    expect(result.valueOrNull?.state, ReminderPermissionState.notRequested);
  });

  test(
    'requestPermissions preserves denied and permanently denied states',
    () async {
      when(() => dataSource.requestPermissions()).thenAnswer(
        (_) async => const ReminderPermissionInfo(
          state: ReminderPermissionState.denied,
          exactAlarmsGranted: false,
        ),
      );

      final deniedResult = await repository.requestPermissions();

      expect(deniedResult.valueOrNull?.state, ReminderPermissionState.denied);
      expect(
        await storage.readBool(
          StorageKeys.remindersBox,
          StorageKeys.reminderPermissionPromptedKey,
        ),
        isTrue,
      );

      when(() => dataSource.requestPermissions()).thenAnswer(
        (_) async => const ReminderPermissionInfo(
          state: ReminderPermissionState.permanentlyDenied,
          exactAlarmsGranted: false,
        ),
      );
      final permanentResult = await repository.requestPermissions();
      expect(
        permanentResult.valueOrNull?.state,
        ReminderPermissionState.permanentlyDenied,
      );
    },
  );

  test('syncTaskReminder cancels existing notification when task is completed or disabled', () async {
    final existingId = await idGenerator.getOrCreateId('t_1');

    final result = await repository.syncTaskReminder(
      makeTask(status: TaskStatus.completed),
      localeCode: 'en',
    );

    expect(result.isSuccess, isTrue);
    expect(result.valueOrNull?.status, ReminderScheduleStatus.disabled);
    verify(() => dataSource.cancelNotification(existingId)).called(1);
    expect(await idGenerator.getExistingId('t_1'), isNull);
  });

  test('reconcileAllReminders cancels stale pending IDs and schedules active tasks idempotently', () async {
    when(() => dataSource.getPermissionStatus()).thenAnswer(
      (_) async => const ReminderPermissionInfo(
        state: ReminderPermissionState.granted,
        exactAlarmsGranted: true,
      ),
    );
    final staleId = await idGenerator.getOrCreateId('t_stale');
    when(() => dataSource.getPendingNotificationIds())
        .thenAnswer((_) async => [staleId]);

    final tasks = [
      makeTask(id: 't_active', title: 'Active', dueTime: '14:00'),
      makeTask(id: 't_done', title: 'Done', status: TaskStatus.completed),
      makeTask(id: 't_past', title: 'Past', dueTime: '08:00'),
    ];

    final result = await repository.reconcileAllReminders(
      tasks,
      localeCode: 'en',
    );

    expect(result.isSuccess, isTrue);
    expect(result.valueOrNull, 1);
    verify(() => dataSource.cancelNotification(staleId)).called(1);
    expect(await idGenerator.getExistingId('t_stale'), isNull);
    verify(
      () => dataSource.scheduleNotification(
        id: any(named: 'id'),
        title: 'Active',
        body: any(named: 'body', that: contains('Due in 30 min')),
        scheduledLocalDateTime: DateTime(2026, 12, 10, 13, 30),
        channelName: 'Task Reminders',
        channelDescription: any(named: 'channelDescription'),
        payload: 't_active',
        actions: any(named: 'actions'),
      ),
    ).called(1);
  });

  test(
    'reconcileAllReminders enforces iOS 60-slot prioritization limit',
    () async {
      when(() => dataSource.isIOSPlatform).thenReturn(true);
      when(() => dataSource.getPermissionStatus()).thenAnswer(
        (_) async => const ReminderPermissionInfo(
          state: ReminderPermissionState.granted,
          exactAlarmsGranted: true,
        ),
      );

      final tasks = List.generate(
        70,
        (i) => makeTask(
          id: 't_$i',
          title: 'Task $i',
          dueDate: DateTime(2026, 12, 11).add(Duration(days: i)),
          dueTime: '10:00',
        ),
      );

      final result = await repository.reconcileAllReminders(
        tasks,
        localeCode: 'en',
      );

      expect(result.isSuccess, isTrue);
      expect(result.valueOrNull, 60);
    },
  );
}
