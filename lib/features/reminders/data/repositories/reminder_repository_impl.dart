// ignore_for_file: prefer_initializing_formals
import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../../../core/storage/local_storage.dart';
import '../../../../core/storage/storage_keys.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../tasks/domain/entities/task.dart';
import '../../domain/entities/reminder_permission_status.dart';
import '../../domain/entities/reminder_schedule_result.dart';
import '../../domain/repositories/reminder_repository.dart';
import '../../domain/services/reminder_time_calculator.dart';
import '../datasources/local_notification_datasource.dart';
import '../services/notification_id_generator.dart';

class ReminderRepositoryImpl implements ReminderRepository {
  ReminderRepositoryImpl({
    required LocalNotificationDataSource dataSource,
    required NotificationIdGenerator idGenerator,
    required LocalStorage storage,
    DateTime Function()? nowProvider,
  }) : _dataSource = dataSource,
       _idGenerator = idGenerator,
       _storage = storage,
       _nowProvider = nowProvider ?? DateTime.now;

  final LocalNotificationDataSource _dataSource;
  final NotificationIdGenerator _idGenerator;
  final LocalStorage _storage;
  final DateTime Function() _nowProvider;

  @override
  Stream<String> get notificationTapTaskIds =>
      _dataSource.notificationTapPayloads;

  @override
  Future<String?> consumeInitialNotificationTaskId() =>
      _dataSource.consumeInitialPayload();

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
      final prioritized = ReminderTimeCalculator.prioritizeUpcoming(
        tasks,
        now: _nowProvider(),
        maxCount: maxLimit,
      );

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
    String localeCode,
  ) async {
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
    if (offset <= 0) {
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

    await _dataSource.scheduleNotification(
      id: id,
      title: task.title,
      body: body,
      scheduledLocalDateTime: computed.reminderDateTime,
      channelName: channelName,
      channelDescription: channelDescription,
      payload: task.id,
    );
  }
}
