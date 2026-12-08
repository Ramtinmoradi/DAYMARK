# DAYMARK — Architecture Guide

## 1. Clean Architecture Layers

DAYMARK maintains strict `Presentation → Domain ← Data` separation:
- **Domain (`domain/`)**: Pure Dart only — zero imports from `flutter`, `hive`, `go_router`, or `data/`.
- **Data (`data/`)**: Implements Domain repositories, serializes models, accesses Hive via `LocalStorage`, and maps exceptions via `ErrorMapper`.
- **Presentation (`presentation/`)**: Feature BLoCs/Cubits depend exclusively on Domain UseCases.

## 2. Localization Architecture

- **Standard `gen-l10n`**: `l10n.yaml` (`synthetic-package: false`) generates `AppLocalizations` into `lib/l10n/` from `app_en.arb` and `app_fa.arb`.
- **Build Default**: `lib/config/app_build_config.dart` (`AppBuildConfig.defaultLanguageCode`).
- **Profile Persistence**: `ProfileLocalDataSourceImpl` reads/writes `app_language_code` in `daymark_settings_box` and resolves language priority (`saved > build config > 'en'`).
- **Global Locale State**: `AppLocaleCubit` (`lib/app/locale/app_locale_cubit.dart`) uses `GetUserProfile` and `SaveAppLanguage` UseCases and drives `MaterialApp.router(locale: ...)` at the application root.
- **Startup Lifecycle**: `bootstrap.dart` loads `GetUserProfile` before `runApp` so the initial route and initial locale are resolved before the first screen renders.
