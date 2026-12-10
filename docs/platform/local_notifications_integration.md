# Local Notifications Integration

## Scope

DAYMARK uses `flutter_local_notifications` 23.0.4 for Android-local task
reminders. The application remains offline-first and does not use push
notifications, Firebase, or a backend.

The repository contains Android native sources and no `ios/` directory. No iOS
project or native scaffolding is included.

## Android channel and alert behavior

Task reminders use the versioned channel:

- ID: `daymark_task_reminders_v2`
- Importance: `high`
- Priority: `high`
- Sound: explicit default notification sound
- Vibration: enabled
- Pattern: `[0, 250, 150, 250]`

The previous `daymark_task_reminders` channel is not reused because Android
does not allow ordinary channel updates to change sound or vibration after the
channel has been created. Startup reconciliation reschedules pending task
reminders through the new channel, using the existing task notification IDs,
so a valid reminder is replaced rather than duplicated.

Notifications are not repeating alarms and do not use full-screen intents or a
foreground service. They remain available until the user dismisses or interacts
with them. Android user-controlled channel settings remain authoritative.

## Scheduling and permissions

The existing behavior remains in place:

- Exact scheduling is used when the platform grants exact-alarm access.
- `inexactAllowWhileIdle` is the fallback.
- Android 13 notification permission is requested contextually.
- Denied and permanently denied states remain distinct.
- Exact-alarm availability is reported separately.
- Reconciliation runs at startup and on application resume.
- Scheduled and boot receivers remain registered.
- Local timezone data is refreshed before scheduling and reconciliation.

The task payload remains the Task ID. Notification IDs continue to be allocated
and persisted by `NotificationIdGenerator`.

## Notification actions

Every task reminder contains two stable actions:

- `task_done`
- `task_snooze`

Both actions set `showsUserInterface: true`. Labels are localized for English
and Persian. The Android `ActionBroadcastReceiver` is registered in
`AndroidManifest.xml` alongside the existing scheduled and boot receivers.

Actions are processed in the normal application/UI isolate:

1. Foreground actions arrive through `onDidReceiveNotificationResponse`.
2. Cold-start actions are read from `getNotificationAppLaunchDetails()`.
3. Cold-start processing begins only after Hive, GetIt, repositories, and use
   cases are initialized.
4. A single application-level handler routes actions to existing use cases.
5. The initial response is consumed once.

No `onDidReceiveBackgroundNotificationResponse` callback or background isolate
is used. No second dependency graph is initialized.

### Done

Done reuses `CompleteTask`, which persists completion and cancels the task's
pending reminder. The task observation stream then updates Dashboard and All
Tasks. Missing, deleted, and already-completed tasks cancel stale reminder state
without creating another reminder.

### Remind me later

Snooze reuses `SnoozeTaskReminder`. It:

- Reads the reminders-owned snooze preference.
- Stores a durable snooze deadline in the reminders Hive box.
- Reuses the task's existing notification ID.
- Replaces the prior pending notification instead of creating a duplicate.
- Preserves the task ID payload.
- Supports repeated snoozes by advancing the stored deadline and rescheduling
  the same notification ID.

Completion, deletion, and task updates clear obsolete snooze state. Reconciliation
preserves future snooze deadlines and does not revert them to the original
due-time reminder.

## Snooze preference

The user-configurable snooze duration is owned by the reminders feature, not
`UserProfile` or `reminderOffsetMinutes`.

- Supported values: 5, 10, 15, 30, and 60 minutes.
- Fresh-install default: 30 minutes.
- Invalid values are rejected without overwriting the stored setting.
- The Profile notification section displays and saves the setting.
- English and Persian labels are provided by the existing localization workflow.

The preference is stored in `daymark_reminders_box` under
`snooze_duration_minutes`. Existing installations without the key receive the
30-minute default.

## Backup and restore

The existing backup schema version remains `1`. `snoozeDurationMinutes` is an
optional setting:

- Existing V1 backups without it remain valid.
- A missing value preserves the current preference on restore.
- A present value is validated against the supported options.
- The preference and transient snooze deadlines are included in restore
  snapshots and rollback.
- Successful restore reconciles reminders and removes stale snooze metadata
  before scheduling the restored tasks.

Internal notification ID mappings remain excluded from the portable backup.

## Automated verification

Automated tests cover:

- Channel ID, importance, priority, sound, vibration, and vibration pattern.
- Stable action IDs and `showsUserInterface: true`.
- Foreground and cold-start response preservation.
- Done and snooze use-case routing.
- Missing and already-completed tasks.
- Repeated snooze and notification-ID reuse.
- Snooze persistence and restart reconciliation.
- Preference default, supported values, persistence, invalid values, and BLoC
  state.
- Backup export/import compatibility and invalid snooze values.
- Existing exact/inexact scheduling and tap navigation behavior.

## Manual Android verification

Verify on a physical Android device or emulator:

1. Schedule a task reminder and confirm the configured channel uses sound and
   vibration.
2. Open the channel settings and confirm the user can change Android-controlled
   behavior.
3. Choose Done while the app is foregrounded, backgrounded, and terminated.
4. Confirm completion, reminder cancellation, and cross-screen synchronization.
5. Choose Remind me later, repeat it, and confirm one notification appears at
   the configured duration.
6. Restart the app and confirm the snooze remains scheduled.
7. Complete or delete a snoozed task and confirm no obsolete reminder remains.
8. Reboot the device and confirm reconciliation.
9. Disable exact alarms and confirm the inexact fallback.
10. Change language and confirm notification titles, bodies, and action labels.

## Remaining platform limitations

- Android OEMs can delay alarms or restrict background execution.
- The user can disable sound/vibration through channel settings.
- A fully terminated app cannot perform work until Android launches the app
  through a notification action or the next app lifecycle.
- Physical-device behavior cannot be replaced by unit tests.
