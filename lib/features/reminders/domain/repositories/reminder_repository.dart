import '../../../../core/result/result.dart';
import '../../../tasks/domain/entities/task.dart';
import '../entities/notification_interaction.dart';
import '../entities/reminder_permission_status.dart';
import '../entities/reminder_schedule_result.dart';

abstract interface class ReminderRepository {
  Future<Result<void>> initialize();

  Future<Result<ReminderPermissionInfo>> getPermissionStatus();

  Future<Result<ReminderPermissionInfo>> requestPermissions();

  Future<Result<bool>> hasPromptedForPermission();

  Future<Result<void>> openNotificationSettings();

  Future<Result<ReminderScheduleOutcome>> syncTaskReminder(
    TaskEntity task, {
    required String localeCode,
  });

  Future<Result<void>> cancelTaskReminder(String taskId);

  Future<Result<ReminderScheduleOutcome>> snoozeTaskReminder(
    TaskEntity task, {
    required String localeCode,
  });

  Future<Result<int>> reconcileAllReminders(
    List<TaskEntity> tasks, {
    required String localeCode,
  });

  Stream<String> get notificationTapTaskIds;

  Stream<NotificationInteraction> get notificationInteractions;

  Future<String?> consumeInitialNotificationTaskId();

  Future<NotificationInteraction?> consumeInitialNotificationInteraction();
}
