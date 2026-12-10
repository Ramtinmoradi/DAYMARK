# DAYMARK Reactive State and Notifications Audit

Audit date: 2026-12-10

## Scope and repository state

This audit was performed against commit
`452715e8e75a2fe7a5d5ebc3029b8b3d7f819d4b` on `master`. The working tree was
clean before implementation. The repository contains Android native sources
and no `ios/` directory.

## Findings

### 1. Task changes are not reactive

**Classification:** CONFIRMED

**Files and classes**

- `lib/core/storage/local_storage.dart`: `LocalStorage`,
  `HiveLocalStorageImpl`
- `lib/features/tasks/data/datasources/task_local_datasource.dart`:
  `TaskLocalDataSource`
- `lib/features/tasks/data/datasources/task_local_datasource_impl.dart`:
  `TaskLocalDataSourceImpl`
- `lib/features/tasks/data/repositories/task_repository_impl.dart`:
  `TaskRepositoryImpl`
- `lib/features/tasks/domain/repositories/task_repository.dart`:
  `TaskRepository`
- `lib/features/tasks/presentation/bloc/task_list/task_list_bloc.dart`:
  `TaskListBloc`
- `lib/features/dashboard/presentation/bloc/dashboard_bloc.dart`:
  `DashboardBloc`
- `lib/app/router/app_router.dart`: `StatefulShellRoute.indexedStack`

**Current implementation and behavior**

Task repositories expose only future-based reads and writes. Hive writes do not
produce a task observation stream. Dashboard and All Tasks use independent
BLoCs that remain alive in the indexed-stack shell. They reload through
initialization, explicit events, or navigation-return callbacks.

**Root cause**

There is no shared reactive source of truth for task mutations. Navigation is
used as an indirect refresh mechanism.

**Impact**

Create, update, complete, restore, delete, duplicate, subtask, project bulk,
and restore operations can leave one retained tab stale.

**Recommended solution**

Expose `Stream<List<TaskEntity>> watchAllTasks()` through the task repository,
observe the tasks box in the data layer, coalesce rapid writes, map models to
entities in the repository, and subscribe once from each owning BLoC.

**Required tests**

- Initial snapshot and every task mutation type.
- Cross-screen synchronization.
- Subscription disposal and duplicate-listener prevention.
- Rapid mutations and stale asynchronous responses.
- Filter, search, sort, and priority preservation.
- Today-only Dashboard behavior.

**Migration or compatibility risks**

No persisted task migration is required. Hive types must not escape the data
layer.

### 2. Navigation-dependent refreshes are unreliable

**Classification:** CONFIRMED

**Files and classes**

- `lib/features/dashboard/presentation/pages/today_dashboard_page.dart`
- `lib/features/tasks/presentation/pages/all_tasks_page.dart`
- `lib/features/tasks/presentation/pages/create_task_page.dart`
- `lib/features/tasks/presentation/pages/task_details_page.dart`

**Current implementation and behavior**

Pages add reload events after `context.push()` returns. The creation success
banner uses `context.go()` for All Tasks, which bypasses that return callback.
Retained tabs are not recreated by tab switches.

**Root cause**

Refresh is coupled to navigation lifecycle instead of persistence changes.

**Impact**

The same mutation can leave Dashboard and All Tasks in inconsistent states.

**Recommended solution**

Make task observations primary and retain explicit load events only as
fallback/manual refresh.

**Required tests**

- Creation from Dashboard and All Tasks.
- Completion/restoration from either screen.
- Editing and details return.
- Success-banner All Tasks action.

**Migration or compatibility risks**

None.

### 3. Notification channel lacks explicit sound and vibration

**Classification:** CONFIRMED

**Files and classes**

- `lib/features/reminders/data/datasources/local_notification_datasource.dart`:
  `LocalNotificationDataSourceImpl`
- `lib/features/reminders/data/repositories/reminder_repository_impl.dart`:
  `ReminderRepositoryImpl`

**Current implementation and behavior**

The resolved dependency is `flutter_local_notifications` 23.0.4. Scheduling
uses high importance and priority, but no explicit channel sound, vibration,
or vibration pattern is configured. The existing channel ID is
`daymark_task_reminders`.

**Root cause**

Channel behavior is not explicitly configured, and Android does not permit
ordinary updates to change sound/vibration after channel creation.

**Impact**

Existing installations may retain a silent or weak-vibration channel.

**Recommended solution**

Use a versioned channel, explicitly configure default sound and a short
bounded vibration pattern, and reconcile existing pending reminders.

**Required tests**

- Channel ID, importance, priority, sound, vibration, and vibration pattern.
- Pending reminder migration without duplicates.
- Exact/inexact fallback and payload preservation.

**Migration or compatibility risks**

Existing pending reminders must be rescheduled. The old channel remains unused.
User-controlled channel settings remain authoritative.

### 4. Notification actions and durable snooze state are absent

**Classification:** CONFIRMED

**Files and classes**

- `lib/features/reminders/data/datasources/local_notification_datasource.dart`
- `lib/features/reminders/data/repositories/reminder_repository_impl.dart`
- `lib/features/reminders/domain/repositories/reminder_repository.dart`
- `lib/features/reminders/domain/usecases/`
- `lib/app/app.dart`
- `android/app/src/main/AndroidManifest.xml`

**Current implementation and behavior**

The callback emits only task payload strings. No action IDs, action definitions,
action coordinator, durable snooze deadline, or snooze use case exists.
Cold-start handling retains only the payload.

**Root cause**

The adapter was implemented for taps and scheduling, not action execution.

**Impact**

Users cannot complete or postpone tasks from notifications, and snooze cannot
survive process termination or reconciliation.

**Recommended solution**

Use `onDidReceiveNotificationResponse` and `getNotificationAppLaunchDetails()`
with `showsUserInterface: true`. Route stable action IDs through an application
coordinator to `CompleteTask` and reminder-domain snooze use cases. Persist
snooze deadline and notification identity in the reminders box.

**Required tests**

- Foreground, background, and cold-start action handling.
- Exactly-once processing.
- Done, repeated snooze, missing/deleted/already-completed tasks.
- Reconciliation after restart.
- Action receiver registration and stable IDs.

**Migration or compatibility risks**

Existing notification IDs can be reused for snoozed occurrences. The action
receiver must be added without removing existing receivers.

### 5. Snooze duration preference is absent

**Classification:** CONFIRMED

**Files and classes**

- `lib/features/profile/domain/entities/user_profile.dart`
- `lib/features/profile/data/datasources/profile_local_datasource.dart`
- `lib/features/profile/presentation/pages/profile_page.dart`
- `lib/features/reminders/domain/`
- `lib/core/storage/storage_keys.dart`
- `lib/features/backup/data/repositories/backup_repository_impl.dart`

**Current implementation and behavior**

`UserProfile` contains display name, onboarding state, and language only.
Snooze duration is not represented. `reminderOffsetMinutes` is task-level
original-reminder timing and must not be reused for snooze.

**Root cause**

The reminders feature has no preference abstraction or persistence API.

**Impact**

Notification actions cannot use a user-configurable delay, and existing
installations need a backward-compatible default.

**Recommended solution**

Keep the preference in reminders domain/data, expose get/save use cases, and
validate 5/10/15/30/60-minute values with a 30-minute default.

**Required tests**

- Fresh default, persistence/restart, all options, invalid values, Profile
  display/save, and backup/restore.

**Migration or compatibility risks**

Existing installations lack the key and must default to 30 minutes without
overwriting other settings. Existing V1 backups remain valid.

### 6. Task use cases coordinate profile/reminder concerns

**Classification:** PARTIALLY FIXED

**Files and classes**

- `lib/features/tasks/domain/usecases/create_task.dart`
- `update_task.dart`
- `restore_task.dart`
- `duplicate_task.dart`
- `lib/features/tasks/presentation/bloc/create_task/create_task_bloc.dart`
- `task_detail/task_detail_bloc.dart`

**Current implementation and behavior**

Task use cases still inject profile and reminder use cases. Task BLoCs no longer
inject reminder permission use cases directly; duplicated permission prompting
now goes through `ReminderPermissionCoordinator`.

**Root cause**

Cross-feature coordination remains in task-domain use cases, while permission
prompting has been moved to a focused application workflow.

**Impact**

The task domain is harder to reuse and permission prompting is duplicated.

**Recommended solution**

Keep task persistence and task rules in task use cases. Continue using the
application-level reminder coordinator for permission prompting. Avoid moving
all task/reminder orchestration into a broad manager.

**Required tests**

- Task mutation behavior remains unchanged.
- Reminder failure outcomes remain visible.
- Permission prompting occurs once per contextual flow.
- Notification actions use existing task/reminder use cases.

**Migration or compatibility risks**

No data migration. Refactoring must preserve existing outcomes.

### 7. Large presentation files combine responsibilities

**Classification:** CONFIRMED

**Files and classes**

- `lib/features/profile/presentation/pages/profile_page.dart`
- `lib/features/tasks/presentation/pages/create_task_page.dart`
- `lib/features/tasks/presentation/pages/task_details_page.dart`
- `lib/features/tasks/presentation/pages/all_tasks_page.dart`

**Current implementation and behavior**

These files combine page orchestration, UI sections, controllers, navigation,
permission state, backup workflow, and large rendering methods.

**Root cause**

UI sections evolved in-place without extraction.

**Impact**

The files are difficult to review and notification/profile behavior is coupled
to unrelated page code.

**Recommended solution**

Extract coherent sections with independent responsibilities, starting with
Profile notification settings and backup UI. Avoid excessive tiny files.

**Required tests**

- Existing widget behavior and localized labels.
- Profile save, permission, snooze, and backup interactions.

**Migration or compatibility risks**

None.

### 8. Backup and restore already have strong safeguards

**Classification:** ALREADY FIXED

**Files and classes**

- `lib/features/backup/data/repositories/backup_repository_impl.dart`
- `lib/features/backup/domain/usecases/`
- `lib/features/backup/data/services/backup_file_service_impl.dart`

**Current implementation and behavior**

Validation checks schema, required settings, task/project relationships,
duplicate IDs, timestamps, and supported values. Restore snapshots tasks,
projects, and schema-owned settings, rolls back failures, preserves unknown
settings, reports rollback failures, and reconciles reminders.

**Recommended solution**

Keep the existing schema version. Add snooze duration as an optional setting
with a 30-minute fallback, and snapshot/rollback reminder metadata.

**Required tests**

- Existing V1 restore remains valid.
- Optional snooze setting validation and defaulting.
- Failed restore preserves snooze preference and reminder metadata.

**Migration or compatibility risks**

No schema version increase is required if the setting is optional.

### 9. Storage migration is non-destructive

**Classification:** ALREADY FIXED

**Files and classes**

- `lib/core/storage/local_storage.dart`
- `lib/core/storage/storage_keys.dart`
- `test/core/storage/hive_local_storage_test.dart`

**Current implementation and behavior**

Storage version 1 is a compatibility marker and does not clear or rewrite user
records.

**Recommended solution**

Retain this behavior and add reactive observation without changing migration
semantics.

**Required tests**

- Existing records survive initialization and migration-marker failures.

**Migration or compatibility risks**

None.

### 10. Notification permission handling is differentiated

**Classification:** ALREADY FIXED

**Files and classes**

- `lib/features/reminders/data/datasources/local_notification_datasource.dart`
- `lib/features/reminders/data/repositories/reminder_repository_impl.dart`
- `lib/features/reminders/domain/entities/reminder_permission_status.dart`
- `android/app/src/main/kotlin/com/example/daymark/MainActivity.kt`

**Current implementation and behavior**

The implementation distinguishes not-requested, denied, permanently denied,
unsupported, and granted states and performs Android rationale checks.

**Recommended solution**

Preserve existing behavior while integrating actions and snooze.

**Required tests**

- Permission state transitions and exact-alarm fallback.

**Migration or compatibility risks**

None.

### 11. Notification ID allocation is serialized and collision-safe

**Classification:** ALREADY FIXED

**Files and classes**

- `lib/features/reminders/data/services/notification_id_generator.dart`
- `test/features/reminders/notification_id_generator_test.dart`

**Current implementation and behavior**

Notification IDs are persisted, allocated serially, checked for collisions,
wrapped safely, and removed when stale.

**Recommended solution**

Reuse the existing allocator for original and snoozed reminders.

**Required tests**

- Concurrent allocation, boundary behavior, and stale cleanup.

**Migration or compatibility risks**

None.

### 12. iOS native integration

**Classification:** NOT APPLICABLE

The repository has no `ios/` directory. No iOS project or native scaffolding
will be created.

### 13. Backend, cloud, or network-dependent functionality

**Classification:** NOT APPLICABLE

DAYMARK remains local-only and offline-first. No backend, Firebase,
authentication, analytics, cloud synchronization, push notifications, or
network-dependent feature is part of this implementation.

## Implementation status

- Reactive task observation is implemented through Hive box changes,
  `TaskLocalDataSource`, `TaskRepository`, `WatchAllTasks`, and both task
  BLoCs. Navigation-return reloads are no longer the primary synchronization
  mechanism.
- The notification channel is versioned as `daymark_task_reminders_v2` with
  explicit sound and vibration. Existing pending reminders are reconciled
  through the new channel.
- Notification actions use stable IDs, `showsUserInterface: true`, the normal
  application isolate, and one-time cold-start response consumption.
- Done reuses `CompleteTask`; snooze uses reminder-domain scheduling and
  durable reminder-box metadata.
- Snooze duration is reminders-owned, defaults to 30 minutes, is configurable
  in Profile, and is optional in existing V1 backups.
- Backup validation, rollback, unknown-setting preservation, and reminder
  reconciliation remain in place.
- Android-only device behavior remains subject to the manual verification
  checklist in `docs/platform/local_notifications_integration.md`.
