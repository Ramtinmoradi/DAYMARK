abstract final class StorageKeys {
  static const String tasksBox = 'daymark_tasks_box';
  static const String projectsBox = 'daymark_projects_box';
  static const String settingsBox = 'daymark_settings_box';
  static const String remindersBox = 'daymark_reminders_box';

  /// Dedicated box for schema/migration markers so clearing [settingsBox]
  /// never deletes the migration state.
  static const String migrationBox = 'daymark_migration_box';

  static const String notificationsReadKey = 'notifications_read';
  static const String acknowledgedUpcomingSignatureKey =
      'acknowledged_upcoming_signature';
  static const String displayNameKey = 'display_name';
  static const String profileOnboardingCompletedKey =
      'profile_onboarding_completed';
  static const String appLanguageCodeKey = 'app_language_code';
  static const String storageVersionKey = 'local_storage_version';
  static const String nextNotificationIdKey = 'next_notification_id';
  static const String reminderPermissionPromptedKey =
      'reminder_permission_prompted';
  static const String snoozeDurationMinutesKey = 'snooze_duration_minutes';
  static const String snoozeDeadlinePrefix = 'snooze_deadline_';

  /// Version 1: Compatibility marker for existing local data.
  /// Future migrations must preserve records and migrate them individually.
  static const int currentStorageVersion = 1;
}
