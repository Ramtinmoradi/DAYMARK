# DAYMARK — Architecture Guide

## 1. Clean Architecture Layers

DAYMARK maintains strict `Presentation → Domain ← Data` separation:
- **Domain (`domain/`)**: Pure Dart only — zero imports from `flutter`, `hive`, `go_router`, `flutter_local_notifications`, or `data/`.
- **Data (`data/`)**: Implements Domain repositories, serializes models, accesses Hive via `LocalStorage`, interfaces with `LocalNotificationDataSource`, and maps exceptions via `ErrorMapper`.
- **Presentation (`presentation/`)**: Feature BLoCs/Cubits depend exclusively on Domain UseCases (or `ReminderRepository` for permission checks/routing) and emit typed state/status enums localized in the UI layer.

## 2. Localization Architecture

- **Standard `gen-l10n`**: `l10n.yaml` (`synthetic-package: false`) generates `AppLocalizations` into `lib/l10n/` from `app_en.arb` and `app_fa.arb`.
- **Build Default**: `lib/config/app_build_config.dart` (`AppBuildConfig.defaultLanguageCode`).
- **Profile Persistence**: `ProfileLocalDataSourceImpl` reads/writes `app_language_code` in `daymark_settings_box` and resolves language priority (`saved > build config > 'en'`).
- **Global Locale State**: `AppLocaleCubit` (`lib/app/locale/app_locale_cubit.dart`) uses `GetUserProfile` and `SaveAppLanguage` UseCases and drives `MaterialApp.router(locale: ...)` at the application root.
- **Startup Lifecycle**: `bootstrap.dart` loads `GetUserProfile` before `runApp` so the initial route and initial locale are resolved before the first screen renders.

## 3. Local Notifications Architecture (`lib/features/reminders/`)

- **Pure Domain Calculator**: `ReminderTimeCalculator` computes reminder fire times (`0`, `15`, `30`, `60` min offsets) and prioritizes up to `60` soonest reminders on iOS.
- **Persistent Notification IDs**: `NotificationIdGenerator` stores monotonic collision-free 32-bit integer IDs per task in `daymark_reminders_box`.
- **Plugin Adapter**: `LocalNotificationDataSourceImpl` wraps `flutter_local_notifications` (`^23.0.4`), `flutter_timezone`, and `timezone`, supporting exact alarms with automatic `inexactAllowWhileIdle` fallback.
- **Lifecycle Reconciliation**: `DaymarkApp` (`WidgetsBindingObserver`) runs `ReconcileReminders` on startup and `AppLifecycleState.resumed`, and routes notification taps (warm and cold start) to `/tasks/:id`.

## 4. Local Backup & Restore (`lib/features/backup/`)

- `BackupRepositoryImpl` exports `tasks`, `projects`, and `settings` as versioned JSON (`schemaVersion: 1`) while excluding device-local `migrationBox` and `remindersBox`.
- Imports validate JSON structure and reject duplicate IDs before mutating Hive, snapshot existing boxes for rollback on error, and trigger `reconcileAllReminders` after restore.
