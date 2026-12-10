# Local Notifications Integration

## Repository Status

- Android native project: present.
- iOS native project: absent.
- No iOS scaffolding was generated as part of this audit.
- The application remains local-only and offline-first.

## Verified Android Integration

The following configuration is present in the inspected source:

- `POST_NOTIFICATIONS` for Android 13+ runtime permission requests.
- `RECEIVE_BOOT_COMPLETED` for persisted notification restoration after reboot.
- `SCHEDULE_EXACT_ALARM` for exact scheduling when the platform grants it.
- `ScheduledNotificationReceiver` and `ScheduledNotificationBootReceiver` registrations.
- Core-library desugaring enabled with `com.android.tools:desugar_jdk_libs:2.1.4`.
- A high-importance channel named `daymark_task_reminders`.
- Exact scheduling when available, with `inexactAllowWhileIdle` fallback.
- Local timezone refresh before scheduling and reconciliation.
- A native method channel for Android permission rationale checks.
- Notification tap payloads containing the Task ID.
- Release builds no longer use the debug signing key.

Android internet and network-state permissions were removed because the application does not require network access.

## Android Manual Verification

The following must be verified on a physical device or emulator:

1. Grant notification permission on Android 13+ and confirm a reminder appears.
2. Deny once and confirm the app reports a normal denial.
3. Select “Don’t ask again” and confirm the app reports permanent denial.
4. Disable exact alarms and confirm the app falls back to inexact scheduling.
5. Reboot the device and confirm persisted schedules are restored by the plugin.
6. Change the device timezone and reopen/resume the app; confirm reconciliation updates local schedule times.
7. Tap a notification from terminated, background, and foreground states.
8. Verify a deleted or unavailable Task opens a safe not-found state.

## iOS Integration Required

Because the repository does not contain an `ios/` directory, no iOS project configuration was generated or modified. When an iOS project is added, it must include:

- Notification authorization for alert, badge, and sound.
- `UNUserNotificationCenter` initialization and tap handling.
- App lifecycle integration for launch and resume.
- Local timezone and DST-safe `TZDateTime` scheduling.
- A documented pending-notification limit strategy (the app currently caps reconciliation to 60).
- A real-device test for permission denial and settings navigation.
- Signing and provisioning configuration maintained separately from application source.

The Dart-side notification adapter already supports iOS through `flutter_local_notifications`, but native behavior is not verified without an iOS project and device.

## Release Signing

Release builds are intentionally unsigned in the source checkout. A distribution build must configure a private release keystore using secure Gradle properties or CI secrets. Do not commit keystore files or passwords.
