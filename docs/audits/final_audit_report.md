# DAYMARK Final Audit Report

Audit date: 2026-12-10

## A. Initial Audit

The repository was inspected at local commit `4b279baf70660931a065fa03c7bbabc1541f9403` on `master`, tracking `origin/master`. The working tree was clean before the audit. The repository contains Android native sources and no `ios/` directory.

The initial audit is recorded in `docs/audits/pre_implementation_audit.md`.

## B. Confirmed Issues

The following previously reported issues were confirmed:

1. The Hive migration cleared Tasks, Projects, and Settings.
2. Task use cases ignored reminder scheduling/cancellation results.
3. Restore cleared the entire settings box.
4. Restore swallowed rollback failures.
5. Task BLoCs depended directly on `ReminderRepository`.
6. Profile backup/restore used clipboard and a TextField rather than files.
7. A normal permission denial was classified as permanent denial.
8. Notification ID allocation was not concurrency-safe and could wrap into live IDs.
9. Task/reminder failures could be reported as successful operations.
10. Backup validation omitted task/project relationships and strict required-field/type checks.
11. Restore ignored reconciliation failure.
12. Android release builds used the debug signing key.

The following issues were already fixed or not reproducible:

- Flutter analysis was clean before changes.
- `dart fix --dry-run` found no fixes.
- The baseline test suite passed.
- Android notification receivers, desugaring, and basic plugin integration were present.
- Notification tap payload routing used the Task ID and the existing Task Details route.
- iOS native integration was not applicable because no `ios/` directory exists.

## C. Implemented Fixes

### Data Safety and Migration

- `lib/core/storage/local_storage.dart`
  - Removed destructive clearing from storage migration.
  - Added integer-entry reads for safe notification-ID collision checks.
- `lib/core/storage/storage_keys.dart`
  - Documented storage version 1 as a non-destructive compatibility marker.
- `test/core/storage/hive_local_storage_test.dart`
  - Added existing-record preservation, idempotency, and migration-marker failure tests.

### Task and Reminder Outcomes

- `lib/features/tasks/domain/entities/task_mutation_outcome.dart`
  - Added typed task/reminder operation outcomes.
- Task use cases:
  - `create_task.dart`
  - `update_task.dart`
  - `complete_task.dart`
  - `restore_task.dart`
  - `duplicate_task.dart`
  - `delete_task.dart`
- `lib/features/tasks/presentation/bloc/create_task/create_task_bloc.dart`
- `lib/features/tasks/presentation/bloc/task_detail/task_detail_bloc.dart`
- `lib/features/tasks/presentation/bloc/task_detail/task_detail_state.dart`
- `lib/features/tasks/presentation/pages/task_details_page.dart`
  - Removed direct repository dependencies from task BLoCs.
  - Surfaced actual scheduling/cancellation failures while preserving successful task persistence.
- `test/features/tasks/task_usecases_and_bloc_test.dart`
  - Added reminder scheduling and cancellation failure assertions.

### Backup and Restore

- `lib/features/backup/data/repositories/backup_repository_impl.dart`
  - Added strict schema/type/timestamp validation.
  - Added duplicate and task/project relationship checks.
  - Preserved unknown settings.
  - Replaced only schema-owned settings.
  - Added snapshot/rollback for tasks, projects, and settings.
  - Reports original and rollback failures together.
  - Treats reconciliation failure as a restore failure and restores prior reminders.
- `lib/core/error/failures.dart`
  - Added `BackupRestoreFailure`.
- `test/features/backup/backup_repository_impl_test.dart`
  - Added unsupported schema, missing fields, relationship, settings preservation, reconciliation failure, and rollback failure tests.

### File-Based Backup UX

- `lib/features/backup/domain/services/backup_file_service.dart`
- `lib/features/backup/data/services/backup_file_service_impl.dart`
- `lib/features/backup/domain/usecases/pick_backup_file.dart`
- `lib/features/backup/domain/usecases/save_backup_file.dart`
- `lib/features/profile/presentation/pages/profile_page.dart`
  - Added local JSON file selection and save dialogs.
  - Removed clipboard/TextField-based backup workflow.
  - Added localized success/error states.
- `test/features/backup/backup_file_usecases_test.dart`
  - Added selection, cancellation, save, and failure tests.

### Notification Permissions

- `lib/features/reminders/domain/entities/reminder_permission_status.dart`
  - Added `notRequested`.
- `lib/features/reminders/data/datasources/local_notification_datasource.dart`
- `lib/features/reminders/data/repositories/reminder_repository_impl.dart`
- `android/app/src/main/kotlin/com/example/daymark/MainActivity.kt`
  - Added Android rationale-based permanent-denial detection.
  - Correctly distinguishes ordinary denial from permanent denial.
- `lib/features/profile/presentation/pages/profile_page.dart`
  - Added permission status, exact-alarm availability, enable/settings actions, and resume recheck.
- `test/features/reminders/reminder_repository_impl_test.dart`
  - Added permission-state tests.

### Notification IDs and Reconciliation

- `lib/features/reminders/data/services/notification_id_generator.dart`
  - Added serialized allocation, persisted collision checking, safe wraparound, and stale mapping cleanup.
- `lib/features/reminders/data/repositories/reminder_repository_impl.dart`
  - Removed stale mappings after cancellation and reconciliation.
- `test/features/reminders/notification_id_generator_test.dart`
  - Added concurrency, boundary, restart, and cancellation tests.

### Timezone and Tap Navigation

- `lib/features/reminders/data/datasources/local_notification_datasource.dart`
  - Added injectable timezone provider for deterministic tests.
- `test/features/reminders/local_notification_timezone_test.dart`
  - Added timezone refresh and DST offset tests.
- `lib/app/app.dart`
- `lib/app/router/app_router.dart`
- `test/app/notification_tap_navigation_test.dart`
  - Added testable router injection and warm/cold-start tap navigation tests.

### Native and Dependency Configuration

- `pubspec.yaml`
- `pubspec.lock`
  - Added `file_picker` and `share_plus` dependencies.
- `android/app/src/main/AndroidManifest.xml`
  - Removed unnecessary INTERNET and NETWORK_STATE permissions.
- `android/app/build.gradle.kts`
  - Removed debug signing from release builds.
- `android/settings.gradle.kts`
  - Replaced unreachable Aliyun repositories with Google/Maven Central/Gradle Plugin Portal.
  - Updated Kotlin to `2.4.20`.
- `docs/platform/local_notifications_integration.md`
  - Documented verified Android integration and manual iOS/device requirements.

## D. Data Safety

- The migration no longer clears any user box.
- Existing records are preserved across restart and migration-marker failure.
- Restore validates the entire plan before mutation.
- Restore snapshots tasks, projects, and schema-owned settings.
- Unknown settings are not deleted.
- Rollback failure is surfaced with both failure messages.
- Reminder reconciliation failure is not silently converted to success.
- Notification ID allocation is serialized and checks all persisted mappings.

## E. Architecture

- Presentation task BLoCs now depend on Domain UseCases only.
- Reminder scheduling/cancellation use cases are reused by task use cases.
- Task mutation outcomes carry the persisted task plus the actual reminder result/failure.
- Backup file operations use a Domain interface with a plugin-backed Data implementation.
- Domain remains independent from Flutter/plugin classes.
- GetIt registrations were updated for all new use cases and services.

## F. Tests

Final test suite: **49 tests passed**.

New or expanded coverage includes:

- Hive migration preservation and failure.
- Task reminder scheduling/cancellation failures.
- Backup schema, relationships, settings, rollback, and reconciliation.
- File selection/save/cancellation.
- Permission state classification.
- Notification ID concurrency, boundary, persistence, and cleanup.
- Timezone refresh and DST.
- Warm and cold-start notification tap navigation.

## G. Verification

Executed commands:

- `flutter --version`: exit 0; Flutter `3.50.2`, Dart `3.14.2`.
- `dart --version`: exit 0; Dart `3.14.2`.
- `flutter pub get`: exit 0.
- `dart fix --dry-run`: exit 0; no fixes suggested.
- `dart format --output=none --set-exit-if-changed .`: exit 0; 0 files changed.
- `flutter analyze`: exit 0; no issues.
- `flutter test`: exit 0; 49 tests passed.
- `flutter build apk --debug`: not completed. The first attempt failed because the configured Aliyun Maven endpoint was unreachable. After replacing it with standard repositories, the second attempt remained in Gradle dependency resolution for more than eight minutes and was stopped. No APK artifact was claimed.

The Android build warning about migrating to Built-in Kotlin remains informational and does not block the current build configuration.

## H. Native Integration

Implemented and source-verified:

- Android 13 notification permission.
- Exact alarm fallback.
- Boot receivers.
- Notification channel.
- Core-library desugaring.
- Android rationale-based permanent-denial detection.
- Notification tap payload and routing.
- Local timezone refresh and reconciliation.

Manual device verification remains required for permission prompts, exact alarms, reboot behavior, timezone changes, and notification taps.

No iOS project exists. No iOS scaffolding was generated. iOS integration instructions are documented in `docs/platform/local_notifications_integration.md`.

## I. Remaining Risks

- Android native behavior was not fully verified because Gradle dependency resolution did not complete in this environment.
- iOS native behavior is not verifiable without an iOS project and device.
- Release signing credentials were not available; release builds remain unsigned until configured securely.
- A fully terminated app cannot detect every timezone change until the app starts or receives a platform event.
- File picker/share behavior must still be exercised on physical Android/iOS devices.

## J. Release Candidate

Archive path:

`/home/ramtinmoradiii/Project/Flutter/daymark/daymark-offline-v1-release-candidate-fixed.zip`

The archive excludes `.git`, `.dart_tool`, build outputs, Gradle caches, local properties, IDE metadata, and the archive itself.
