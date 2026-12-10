abstract final class AppConstants {
  static const String appName = 'DAYMARK';
  static const int defaultReminderOffsetMinutes = 30;
  static const List<int> reminderOffsets = [0, 15, 30, 60];
  static const String defaultDueTime = '10:30 AM';
  static const String unassignedProjectLabel = 'Unassigned';
  static const int upcomingWindowDays = 7;

  /// Safe ceiling below iOS's 64 pending local notification limit.
  static const int maxIosPendingNotifications = 60;

  /// Backup JSON schema version.
  static const int backupSchemaVersion = 1;
}
