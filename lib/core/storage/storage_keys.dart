abstract final class StorageKeys {
  static const String tasksBox = 'daymark_tasks_box';
  static const String projectsBox = 'daymark_projects_box';
  static const String settingsBox = 'daymark_settings_box';

  /// Dedicated box for schema/migration markers so clearing [settingsBox]
  /// never deletes the migration state.
  static const String migrationBox = 'daymark_migration_box';

  static const String notificationsReadKey = 'notifications_read';
  static const String displayNameKey = 'display_name';
  static const String profileOnboardingCompletedKey =
      'profile_onboarding_completed';
  static const String appLanguageCodeKey = 'app_language_code';
  static const String storageVersionKey = 'local_storage_version';

  /// Version 1: One-time reset of pre-release demo/seeded data.
  static const int currentStorageVersion = 1;
}
