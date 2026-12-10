import '../../core/usecase/usecase.dart';
import '../../features/reminders/domain/usecases/get_reminder_permission_status.dart';
import '../../features/reminders/domain/usecases/has_prompted_for_reminder_permissions.dart';
import '../../features/reminders/domain/usecases/request_reminder_permissions.dart';

class ReminderPermissionCoordinator {
  const ReminderPermissionCoordinator({
    required this._getReminderPermissionStatus,
    required this._hasPromptedForReminderPermissions,
    required this._requestReminderPermissions,
  });

  final GetReminderPermissionStatus _getReminderPermissionStatus;
  final HasPromptedForReminderPermissions _hasPromptedForReminderPermissions;
  final RequestReminderPermissions _requestReminderPermissions;

  Future<void> ensureForReminder({
    required bool reminderEnabled,
    bool isCompleted = false,
  }) async {
    if (!reminderEnabled || isCompleted) return;
    final permissionResult = await _getReminderPermissionStatus(
      const NoParams(),
    );
    if (permissionResult.valueOrNull?.isGranted ?? false) return;
    final promptedResult = await _hasPromptedForReminderPermissions(
      const NoParams(),
    );
    if (!(promptedResult.valueOrNull ?? false)) {
      await _requestReminderPermissions(const NoParams());
    }
  }
}
