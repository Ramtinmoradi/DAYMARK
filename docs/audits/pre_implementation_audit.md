# DAYMARK Pre-Implementation Audit

Audit date: 2026-12-10

## Repository State

- Repository: `Ramtinmoradi/DAYMARK`
- Remote: `https://github.com/Ramtinmoradi/DAYMARK.git`
- Branch: `master`
- Tracking: `origin/master`
- Latest inspected commit: `4b279baf70660931a065fa03c7bbabc1541f9403`
- Commit subject: `docs: document backup and reminders`
- Working tree before this audit: clean
- The local checkout was inspected directly. No remote fetch or external repository history was used.
- The project contains Android native sources but no `ios/` directory.

## Architecture Overview

- Flutter/Dart application using Clean Architecture-style feature folders.
- Domain entities, repositories, and use cases are separated from Hive and plugin adapters.
- `HiveLocalStorageImpl` owns local boxes and JSON serialization.
- Task and project repositories use dedicated Hive datasources.
- Reminder scheduling is implemented by `ReminderRepositoryImpl` over `LocalNotificationDataSourceImpl`.
- Backup and restore are implemented in `BackupRepositoryImpl`.
- GetIt provides dependency injection; GoRouter handles application navigation.
- English and Persian ARB resources are generated into `lib/l10n`.
- The application is local-only and has no backend, authentication, analytics, or Firebase integration.

## Confirmed Findings

### 1. Destructive Hive migration

- **Files:** `lib/core/storage/local_storage.dart`, `lib/core/storage/storage_keys.dart`
- **Class/method:** `HiveLocalStorageImpl._runVersionedMigrations`
- **Problem:** Every storage version below `1` clears Tasks, Projects, and Settings.
- **Why it is a problem:** A fresh install or an upgrade from a pre-v1 layout can permanently delete existing user data. The migration marker is not evidence that the old records were safely migrated.
- **Reproduction:** Create records in the three boxes, omit or set `local_storage_version` below `1`, then initialize `HiveLocalStorageImpl`.
- **Severity:** Critical
- **Recommended fix:** Make migration non-destructive. Preserve records, migrate records individually where required, and only advance the version after successful deterministic processing.
- **Automated testing:** Yes.

### 2. Task operations ignore reminder synchronization failures

- **Files:** `lib/features/tasks/domain/usecases/create_task.dart`, `update_task.dart`, `complete_task.dart`, `restore_task.dart`, `duplicate_task.dart`, `delete_task.dart`; `lib/features/tasks/presentation/bloc/create_task/create_task_bloc.dart`; `task_detail/task_detail_bloc.dart`
- **Problem:** Use cases await reminder operations but ignore their `Result` values. BLoCs independently infer status from permission/calculation checks instead of using the actual schedule result.
- **Why it is a problem:** A task can be reported as successfully saved while scheduling failed, and an obsolete reminder can remain after a failed update/cancellation.
- **Reproduction:** Persist a valid task while `syncTaskReminder` or `cancelTaskReminder` returns `ResultFailure`; the task operation still returns success.
- **Severity:** Critical
- **Recommended fix:** Return a typed task operation outcome containing both the persisted task operation and reminder outcome/failure. Do not claim reminder success unless scheduling actually succeeded.
- **Automated testing:** Yes.

### 3. Restore clears settings and can lose user preferences

- **Files:** `lib/features/backup/data/repositories/backup_repository_impl.dart`
- **Class/method:** `BackupRepositoryImpl.importBackupJson`
- **Problem:** Restore clears the entire settings box, then writes only a subset of known keys.
- **Why it is a problem:** Any settings not represented in schema v1 are deleted. A backup with absent optional settings can also replace existing preferences unexpectedly.
- **Reproduction:** Add a non-backup setting, import a valid backup without that setting, and observe the setting disappear.
- **Severity:** High
- **Recommended fix:** Snapshot and restore only schema-owned settings; preserve unknown keys or explicitly migrate them. Validate required settings and make replacement atomic.
- **Automated testing:** Yes.

### 4. Restore rollback errors are swallowed

- **Files:** `lib/features/backup/data/repositories/backup_repository_impl.dart`
- **Class/method:** `BackupRepositoryImpl.importBackupJson`
- **Problem:** The rollback `catch (_) {}` hides rollback failures and returns only the original exception.
- **Why it is a problem:** The application can report a failed restore without revealing that data remains partially replaced.
- **Reproduction:** Force a write failure during import and a second failure during rollback.
- **Severity:** Critical
- **Recommended fix:** Return a typed failure containing both original and rollback errors, and never swallow rollback exceptions.
- **Automated testing:** Yes.

### 5. Restore does not validate task/project relationships

- **Files:** `lib/features/backup/data/repositories/backup_repository_impl.dart`
- **Class/method:** `BackupRepositoryImpl._parseAndValidate`
- **Problem:** A task may reference a project ID that does not exist in the backup.
- **Why it is a problem:** Restore succeeds with dangling references and inconsistent project/task state.
- **Reproduction:** Import a task with `projectId: "missing"` and a projects list without that ID.
- **Severity:** High
- **Recommended fix:** Validate every non-null task project ID against the parsed project IDs before applying the restore.
- **Automated testing:** Yes.

### 6. Restore ignores reminder reconciliation failure

- **Files:** `lib/features/backup/data/repositories/backup_repository_impl.dart`
- **Class/method:** `BackupRepositoryImpl.importBackupJson`
- **Problem:** `reconcileAllReminders` returns a failure value, but the implementation uses `valueOrNull ?? 0` and reports success.
- **Why it is a problem:** Data may be restored while reminders remain stale or absent, and the UI reports a successful restore.
- **Reproduction:** Return `ResultFailure` from reconciliation during import.
- **Severity:** High
- **Recommended fix:** Treat reconciliation failure as a restore failure or return a typed partial-success outcome with explicit warning and rollback policy.
- **Automated testing:** Yes.

### 7. BLoCs directly depend on ReminderRepository

- **Files:** `lib/features/tasks/presentation/bloc/create_task/create_task_bloc.dart`; `task_detail/task_detail_bloc.dart`; `lib/app/di/injection.config.dart`
- **Problem:** Presentation BLoCs inject and call the domain repository directly even though reminder use cases exist.
- **Why it is a problem:** It violates the intended presentation-to-use-case dependency boundary and duplicates permission/scheduling logic.
- **Reproduction:** Inspect the constructors and imports of the two task BLoCs.
- **Severity:** Medium
- **Recommended fix:** Inject `GetReminderPermissionStatus`, `RequestReminderPermissions`, and task operation outcomes/use cases; remove direct repository dependencies from BLoCs.
- **Automated testing:** Yes.

### 8. Backup UI is not a file workflow

- **Files:** `lib/features/profile/presentation/pages/profile_page.dart`
- **Problem:** Export copies JSON to the clipboard and restore reads JSON from a TextField.
- **Why it is a problem:** It does not provide a real local file save/select workflow and makes large backups cumbersome and error-prone.
- **Reproduction:** Open Profile and inspect backup controls.
- **Severity:** High
- **Recommended fix:** Add a local file service with save/share for export and file selection for import, retaining validation and confirmation.
- **Automated testing:** Widget/service tests where platform APIs can be mocked.

### 9. Permission denial is classified as permanent

- **Files:** `lib/features/reminders/data/datasources/local_notification_datasource.dart`
- **Class/method:** `LocalNotificationDataSourceImpl.requestPermissions`
- **Problem:** Any Android/iOS request rejection is mapped to `permanentlyDenied`.
- **Why it is a problem:** A normal first denial is not permanent and may cause incorrect UI guidance or prevent a future contextual prompt.
- **Reproduction:** Deny an Android 13 notification prompt once and inspect the returned permission state.
- **Severity:** High
- **Recommended fix:** Map request rejection to `denied`; determine permanent denial only from a subsequent settings/status check where the platform supports it.
- **Automated testing:** Yes with platform adapter mocks/tests.

### 10. Notification ID allocation is not concurrency-safe and can wrap

- **Files:** `lib/features/reminders/data/services/notification_id_generator.dart`
- **Class/method:** `NotificationIdGenerator.getOrCreateId`
- **Problem:** The read-modify-write counter is not atomic. Concurrent calls can allocate the same ID. At the 32-bit boundary it resets to `1000`, risking collisions with existing tasks.
- **Why it is a problem:** Two tasks or concurrent scheduling calls can receive the same notification ID, causing replacement/cancellation of the wrong reminder.
- **Reproduction:** Start multiple `getOrCreateId` calls concurrently when no ID is stored, or set the counter to `2147483647`.
- **Severity:** High
- **Recommended fix:** Serialize allocation in-process and use collision checking against persisted mappings. Exhaustion must fail explicitly or allocate from a deterministic free range; never reset over live IDs.
- **Automated testing:** Yes.

### 11. Task model parsing silently substitutes defaults

- **Files:** `lib/features/tasks/data/models/task_model.dart`, `lib/features/projects/data/models/project_model.dart`
- **Problem:** Missing/invalid enum fields and dates are replaced with defaults or parsed with permissive fallbacks.
- **Why it is a problem:** Malformed old records can be silently changed or accepted, contradicting safe data migration and backup validation requirements.
- **Reproduction:** Import a task with missing `priority` or invalid date fields; parsing succeeds with defaults.
- **Severity:** High
- **Recommended fix:** Introduce strict, version-aware parsing for migration/backup, preserve unknown fields, and report malformed records explicitly.
- **Automated testing:** Yes.

### 12. Android release build uses debug signing

- **File:** `android/app/build.gradle.kts`
- **Problem:** The release build type uses `signingConfigs.getByName("debug")`.
- **Why it is a problem:** The generated release artifact is not suitable for a real release and may be rejected by distribution channels.
- **Severity:** High
- **Recommended fix:** Configure a release keystore through secure, non-committed environment/Gradle properties and document the process.
- **Automated testing:** Build verification only; signing cannot be validated without release credentials.

## Already Fixed or Not Reproducible

### Already fixed

- **Flutter analyzer:** `flutter analyze` completed with no issues.
- **Dart fix dry run:** `dart fix --dry-run` reported nothing to fix.
- **Existing test suite:** 27 tests passed.
- **Storage restart behavior:** The existing test proves records survive a restart when storage version is already `1`.
- **Task lifecycle cancellation/scheduling calls:** The code calls cancellation/synchronization on the inspected lifecycle paths, but the return values are ignored.
- **Android notification integration:** Manifest permissions, plugin boot receivers, notification channel scheduling, and core-library desugaring are present.
- **Notification tap routing:** The payload is the Task ID and routing goes to the existing Task Details route. Missing tasks are handled by the page's not-found state.

### Not reproducible / not applicable

- **iOS native integration:** Not applicable to the current checkout because there is no `ios/` directory. No iOS scaffolding should be created.
- **Cloud/backend functionality:** No backend, Firebase, analytics, authentication, or cloud synchronization was found.
- **Internet dependency:** The application uses local storage and local notifications; Android still declares INTERNET/NETWORK_STATE permissions, but no application feature requires them.

## Partially Fixed Findings

### Timezone and reconciliation

- **Files:** `lib/app/app.dart`, `lib/features/reminders/data/datasources/local_notification_datasource.dart`, `lib/features/reminders/domain/usecases/reconcile_reminders.dart`
- **Status:** Startup and resume reconciliation are implemented and the current IANA timezone is refreshed before scheduling.
- **Remaining issue:** A fully terminated app cannot detect an arbitrary timezone change until it starts again. The system also cannot guarantee rescheduling of every missed notification while the app is absent.
- **Severity:** Medium
- **Recommended fix:** Keep startup/resume reconciliation and document platform limits. Add tests for timezone refresh and local-time conversion.

### Native notification integration

- **Status:** Android integration is present. iOS is absent from the repository.
- **Remaining issue:** Android exact-alarm availability and permission states are not exposed in the profile UI, and iOS integration cannot be implemented without native project files.
- **Severity:** Medium

### Notification lifecycle consistency

- **Status:** Stable IDs are reused and `zonedSchedule` replaces the same ID, while completion/deletion cancel the task's ID.
- **Remaining issue:** Scheduling/cancellation failures are ignored, so stale notifications can survive and user operations can appear successful.
- **Severity:** High

## Newly Discovered Issues

1. **Backup validation accepts missing/invalid settings types.** `displayName` is converted with `toString`, `hasCompletedOnboarding` is silently ignored if not boolean, and an invalid language falls back to the default instead of rejecting the backup.
2. **Backup schema metadata is incomplete.** `exportedAt` is not validated as a timestamp and `app` is not checked.
3. **Restore is not atomic.** Clear/write operations are separate and can expose partial data even when rollback succeeds.
4. **Settings snapshot omits unknown settings.** Restore can delete settings that are not currently represented in the backup schema.
5. **Reminder ID mappings are not removed during reconciliation.** Cancelled or out-of-limit IDs remain in storage and can block future allocation or be reused incorrectly.
6. **No test covers permission state transitions.** The existing tests treat a denial as permanent in the BLoC test, reinforcing the incorrect classification.
7. **No test covers concurrent notification ID allocation or allocation exhaustion.**
8. **No test covers restore rollback failure or relation validation.**
9. **No notification tap navigation test exists.**
10. **No file-based backup/restore service or test exists.**

## Prioritized Implementation Plan

1. Replace destructive storage migration with non-destructive, versioned migration behavior and add data-preservation tests.
2. Introduce typed task/reminder operation outcomes and make every task mutation surface scheduling/cancellation failures.
3. Refactor task BLoCs to use reminder use cases rather than `ReminderRepository`.
4. Harden backup validation, snapshot/restore ordering, rollback reporting, relationship checks, and reconciliation failure handling.
5. Implement file-based backup export/import with localized UI states and confirmation.
6. Correct permission-state classification and add permission UI/state tests.
7. Make notification ID allocation concurrency-safe and exhaustion-safe.
8. Add timezone, tap-navigation, localization, and native integration tests where feasible.
9. Update Android release signing configuration/documentation without changing the application identifier.
10. Update audit documentation and create the final release-candidate archive.

## Files Expected to Change

- `lib/core/storage/local_storage.dart`
- `lib/core/storage/storage_keys.dart`
- `lib/features/tasks/domain/entities/` and task use cases
- `lib/features/tasks/presentation/bloc/create_task/`
- `lib/features/tasks/presentation/bloc/task_detail/`
- `lib/features/reminders/domain/entities/`
- `lib/features/reminders/domain/usecases/`
- `lib/features/reminders/data/datasources/local_notification_datasource.dart`
- `lib/features/reminders/data/services/notification_id_generator.dart`
- `lib/features/backup/data/repositories/backup_repository_impl.dart`
- `lib/features/profile/presentation/pages/profile_page.dart`
- `lib/app/app.dart`
- `lib/app/di/injection.config.dart`
- `pubspec.yaml` and `pubspec.lock` if a file workflow package is required
- `android/app/build.gradle.kts` for release signing configuration
- `lib/l10n/app_en.arb`, `lib/l10n/app_fa.arb`, and generated localization files
- Relevant tests under `test/core`, `test/features`, and `test/l10n`
- `docs/platform/local_notifications_integration.md`
- `docs/audits/final_audit_report.md`

## Risks to Existing User Data

- The current migration can destroy Tasks, Projects, and Settings before any data migration occurs.
- Restore clears all settings and cannot guarantee rollback if a later write fails.
- Invalid backup records can be accepted because model parsing has permissive defaults.
- Reminder failures can leave task state and notification state inconsistent.
- Notification ID collisions can cancel or replace another task's reminder.

## Verification Limitations

- Flutter and Dart SDKs are available: Flutter `3.50.2`, Dart `3.14.2`.
- `flutter analyze` passed with no issues.
- `dart fix --dry-run` reported nothing to fix.
- `flutter test` passed all 27 tests.
- Android native sources exist; iOS sources do not.
- Native device behavior, exact alarms, notification permission prompts, boot behavior, notification taps, and file-picker/share behavior require device/emulator verification and were not executed in this audit.
- Release signing credentials are not available in the repository and were not tested.
- No remote fetch was performed; repository state was verified from the local checkout and its configured remote.
