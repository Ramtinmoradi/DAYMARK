// ignore_for_file: prefer_initializing_formals
import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../../../core/storage/local_storage.dart';
import '../../../../core/storage/storage_keys.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../tasks/domain/entities/task.dart';
import '../../domain/entities/notification_interaction.dart';
import '../../domain/entities/reminder_notification_action.dart';
import '../../domain/entities/reminder_permission_status.dart';
import '../../domain/entities/reminder_schedule_result.dart';
import '../../domain/repositories/reminder_preferences_repository.dart';
import '../../domain/repositories/reminder_repository.dart';
import '../../domain/services/reminder_time_calculator.dart';
import '../datasources/local_notification_datasource.dart';
import '../services/notification_id_generator.dart';

class ReminderRepositoryImpl implements ReminderRepository {
  ReminderRepositoryImpl({
    required LocalNotificationDataSource dataSource,
    required NotificationIdGenerator idGenerator,
    required LocalStorage storage,
    required ReminderPreferencesRepository preferencesRepository,
    DateTime Function()? nowProvider,
  }) : _dataSource = dataSource,
       _idGenerator = idGenerator,
       _storage = storage,
       _preferencesRepository = preferencesRepository,
       _nowProvider = nowProvider ?? DateTime.now;

  final LocalNotificationDataSource _dataSource;
  final NotificationIdGenerator _idGenerator;
  final LocalStorage _storage;
  final ReminderPreferencesRepository _preferencesRepository;
  final DateTime Function() _nowProvider;

  static const String _snoozeDeadlinePrefix = StorageKeys.snoozeDeadlinePrefix;

  @override
  Stream<String> get notificationTapTaskIds =>
      _dataSource.notificationTapPayloads;

  @override
  Stream<NotificationInteraction> get notificationInteractions =>
      _dataSource.notificationInteractions;

  @override
  Future<String?> consumeInitialNotificationTaskId() =>
      _dataSource.consumeInitialPayload();

  @override
  Future<NotificationInteraction?> consumeInitialNotificationInteraction() =>
      _dataSource.consumeInitialInteraction();

  @override
  Future<Result<void>> initialize() async {
    try {
      await _dataSource.initialize();
      return const Success(null);
    } catch (e) {
      return ResultFailure(ReminderFailure(e.toString()));
    }
  }

  @override
  Future<Result<ReminderPermissionInfo>> getPermissionStatus() async {
    try {
      await _dataSource.initialize();
      final status = await _dataSource.getPermissionStatus();
      if (status.state == ReminderPermissionState.denied) {
        final prompted = await hasPromptedForPermission();
        if (prompted.valueOrNull == false) {
          return Success(
            ReminderPermissionInfo(
              state: ReminderPermissionState.notRequested,
              exactAlarmsGranted: status.exactAlarmsGranted,
            ),
          );
        }
      }
      return Success(status);
    } catch (e) {
      return ResultFailure(ReminderFailure(e.toString()));
    }
  }

  @override
  Future<Result<ReminderPermissionInfo>> requestPermissions() async {
    try {
      await _dataSource.initialize();
      final status = await _dataSource.requestPermissions();
      await _storage.writeBool(
        StorageKeys.remindersBox,
        StorageKeys.reminderPermissionPromptedKey,
        true,
      );
      return Success(status);
    } catch (e) {
      return ResultFailure(ReminderFailure(e.toString()));
    }
  }

  @override
  Future<Result<bool>> hasPromptedForPermission() async {
    try {
      final prompted = await _storage.readBool(
        StorageKeys.remindersBox,
        StorageKeys.reminderPermissionPromptedKey,
      );
      return Success(prompted ?? false);
    } catch (e) {
      return ResultFailure(ReminderFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> openNotificationSettings() async {
    try {
      await _dataSource.openNotificationSettings();
      return const Success(null);
    } catch (e) {
      return ResultFailure(ReminderFailure(e.toString()));
    }
  }

  @override
  Future<Result<ReminderScheduleOutcome>> syncTaskReminder(
    TaskEntity task, {
    required String localeCode,
  }) async {
    try {
      await _dataSource.initialize();
      await _clearSnooze(task.id);
      final calc = ReminderTimeCalculator.calculate(task, now: _nowProvider());

      if (!calc.isEligible) {
        final existingId = await _idGenerator.getExistingId(task.id);
        if (existingId != null) {
          await _dataSource.cancelNotification(existingId);
          await _idGenerator.removeId(task.id);
        }
        final status = switch (calc.failureReason!) {
          ReminderCalculationFailureReason.reminderDisabled ||
          ReminderCalculationFailureReason.taskCompleted =>
            ReminderScheduleStatus.disabled,
          ReminderCalculationFailureReason.invalidDueTime =>
            ReminderScheduleStatus.skippedInvalidTime,
          ReminderCalculationFailureReason.inPast =>
            ReminderScheduleStatus.skippedPast,
        };
        return Success(
          ReminderScheduleOutcome(taskId: task.id, status: status),
        );
      }

      final permission = await _dataSource.getPermissionStatus();
      if (!permission.isGranted &&
          permission.state != ReminderPermissionState.unsupported) {
        return Success(
          ReminderScheduleOutcome(
            taskId: task.id,
            status: ReminderScheduleStatus.permissionDenied,
          ),
        );
      }

      final computed = calc.computed!;
      final notificationId = await _idGenerator.getOrCreateId(task.id);
      await _scheduleComputed(notificationId, computed, localeCode);

      return Success(
        ReminderScheduleOutcome(
          taskId: task.id,
          status: ReminderScheduleStatus.scheduled,
          scheduledAt: computed.reminderDateTime,
        ),
      );
    } catch (e) {
      return ResultFailure(ReminderFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> cancelTaskReminder(String taskId) async {
    try {
      await _dataSource.initialize();
      await _clearSnooze(taskId);
      final existingId = await _idGenerator.getExistingId(taskId);
      if (existingId != null) {
        await _dataSource.cancelNotification(existingId);
        await _idGenerator.removeId(taskId);
      }
      return const Success(null);
    } catch (e) {
      return ResultFailure(ReminderFailure(e.toString()));
    }
  }

  @override
  Future<Result<ReminderScheduleOutcome>> snoozeTaskReminder(
    TaskEntity task, {
    required String localeCode,
  }) async {
    try {
      await _dataSource.initialize();
      if (task.isCompleted || !task.reminderEnabled) {
        await _clearSnooze(task.id);
        final existingId = await _idGenerator.getExistingId(task.id);
        if (existingId != null) {
          await _dataSource.cancelNotification(existingId);
          await _idGenerator.removeId(task.id);
        }
        return Success(
          ReminderScheduleOutcome(
            taskId: task.id,
            status: ReminderScheduleStatus.disabled,
          ),
        );
      }

      final permission = await _dataSource.getPermissionStatus();
      if (!permission.isGranted &&
          permission.state != ReminderPermissionState.unsupported) {
        return Success(
          ReminderScheduleOutcome(
            taskId: task.id,
            status: ReminderScheduleStatus.permissionDenied,
          ),
        );
      }

      final durationResult = await _preferencesRepository
          .getSnoozeDurationMinutes();
      if (durationResult.isFailure) {
        return ResultFailure(durationResult.failureOrNull!);
      }
      final scheduledAt = _nowProvider().add(
        Duration(minutes: durationResult.valueOrNull!),
      );
      final notificationId = await _idGenerator.getOrCreateId(task.id);
      await _storage.writeString(
        StorageKeys.remindersBox,
        _snoozeDeadlineKey(task.id),
        scheduledAt.toIso8601String(),
      );

      try {
        await _scheduleComputed(
          notificationId,
          ComputedTaskReminder(
            task: task,
            dueDateTime: task.dueDate,
            reminderDateTime: scheduledAt,
          ),
          localeCode,
          isSnooze: true,
        );
      } catch (_) {
        await _clearSnooze(task.id);
        rethrow;
      }

      return Success(
        ReminderScheduleOutcome(
          taskId: task.id,
          status: ReminderScheduleStatus.scheduled,
          scheduledAt: scheduledAt,
        ),
      );
    } catch (error) {
      return ResultFailure(ReminderFailure(error.toString()));
    }
  }

  @override
  Future<Result<int>> reconcileAllReminders(
    List<TaskEntity> tasks, {
    required String localeCode,
  }) async {
    try {
      await _dataSource.initialize();
      await _dataSource.refreshLocalTimezone();

      final maxLimit = _dataSource.isIOSPlatform
          ? AppConstants.maxIosPendingNotifications
          : null;
      final referenceNow = _nowProvider();
      final taskById = {for (final task in tasks) task.id: task};
      final snoozeEntries = await _storage.readStringEntries(
        StorageKeys.remindersBox,
      );
      final snoozeByTaskId = <String, DateTime>{};

      for (final entry in snoozeEntries.entries) {
        if (!entry.key.startsWith(_snoozeDeadlinePrefix)) continue;
        final taskId = entry.key.substring(_snoozeDeadlinePrefix.length);
        final task = taskById[taskId];
        final deadline = DateTime.tryParse(entry.value);
        if (task == null ||
            task.isCompleted ||
            !task.reminderEnabled ||
            deadline == null ||
            !deadline.isAfter(referenceNow)) {
          await _deleteSnooze(taskId);
          continue;
        }
        snoozeByTaskId[taskId] = deadline;
      }

      final candidates = <ComputedTaskReminder>[];
      for (final task in tasks) {
        final snoozeAt = snoozeByTaskId[task.id];
        if (snoozeAt != null) {
          candidates.add(
            ComputedTaskReminder(
              task: task,
              dueDateTime: task.dueDate,
              reminderDateTime: snoozeAt,
            ),
          );
          continue;
        }
        final result = ReminderTimeCalculator.calculate(
          task,
          now: referenceNow,
        );
        if (result.isEligible) {
          candidates.add(result.computed!);
        }
      }
      candidates.sort(
        (a, b) => a.reminderDateTime.compareTo(b.reminderDateTime),
      );
      final prioritized = maxLimit == null
          ? candidates
          : candidates.take(maxLimit).toList();

      final permission = await _dataSource.getPermissionStatus();
      final pendingIds = await _dataSource.getPendingNotificationIds();

      if (!permission.isGranted &&
          permission.state != ReminderPermissionState.unsupported) {
        for (final id in pendingIds) {
          await _dataSource.cancelNotification(id);
        }
        await _idGenerator.removeIdsNotIn(const {});
        return const Success(0);
      }

      final desiredById = <int, ComputedTaskReminder>{};
      for (final item in prioritized) {
        final notifId = await _idGenerator.getOrCreateId(item.task.id);
        desiredById[notifId] = item;
      }

      for (final pendingId in pendingIds) {
        if (!desiredById.containsKey(pendingId)) {
          await _dataSource.cancelNotification(pendingId);
        }
      }
      await _idGenerator.removeIdsNotIn(desiredById.keys.toSet());

      for (final entry in desiredById.entries) {
        await _scheduleComputed(entry.key, entry.value, localeCode);
      }

      return Success(desiredById.length);
    } catch (e) {
      return ResultFailure(ReminderFailure(e.toString()));
    }
  }

  Future<void> _scheduleComputed(
    int id,
    ComputedTaskReminder computed,
    String localeCode, {
    bool isSnooze = false,
  }) async {
    final task = computed.task;
    final isFa = localeCode == 'fa';
    final channelName = isFa ? 'یادآور کارها' : 'Task Reminders';
    final channelDescription = isFa
        ? 'یادآورهای زمان‌بندی‌شده برای کارهای پیش رو'
        : 'Scheduled reminders for upcoming tasks';

    final offset = task.reminderOffsetMinutes;
    final displayTime = DateTimeUtils.formatDisplayTime(
      task.dueTime,
      localeCode,
    );

    final String timingText;
    if (isSnooze) {
      timingText = isFa ? 'یادآور بعدی' : 'Remind me later';
    } else if (offset <= 0) {
      timingText = isFa ? 'موعد انجام همین الان' : 'Due now';
    } else if (offset == 60) {
      timingText = isFa ? '۱ ساعت تا سررسید' : 'Due in 1 hour';
    } else {
      final formattedOffset = DateTimeUtils.formatInt(offset, localeCode);
      timingText = isFa
          ? '$formattedOffset دقیقه تا سررسید'
          : 'Due in $formattedOffset min';
    }

    final body = '$timingText · $displayTime';
    final actions = [
      ReminderNotificationAction(
        id: LocalNotificationDataSourceImpl.taskDoneActionId,
        title: isFa ? 'انجام شد' : 'Done',
      ),
      ReminderNotificationAction(
        id: LocalNotificationDataSourceImpl.taskSnoozeActionId,
        title: isFa ? 'بعداً یادآوری کن' : 'Remind me later',
      ),
    ];

    await _dataSource.scheduleNotification(
      id: id,
      title: task.title,
      body: body,
      scheduledLocalDateTime: computed.reminderDateTime,
      channelName: channelName,
      channelDescription: channelDescription,
      payload: task.id,
      actions: actions,
    );
  }

  Future<void> _clearSnooze(String taskId) async {
    await _deleteSnooze(taskId);
  }

  Future<void> _deleteSnooze(String taskId) async {
    await _storage.deleteRecord(
      StorageKeys.remindersBox,
      _snoozeDeadlineKey(taskId),
    );
  }

  String _snoozeDeadlineKey(String taskId) => '$_snoozeDeadlinePrefix$taskId';
}
