# DAYMARK — Architectural & Design Decisions

## 1. Localization via Flutter `gen-l10n` (`synthetic-package: false`)
- **Decision**: Use `flutter_localizations` + `intl` + `l10n.yaml` generating `AppLocalizations` directly into `lib/l10n/`.
- **Reasoning**: Keeps `app_en.arb` and `app_fa.arb` as the single translation source of truth with compile-time type safety and ICU plural/placeholder support.

## 2. Build-Time Default vs. Persisted Preference Priority
- **Decision**: Centralize `defaultLanguageCode` in `lib/config/app_build_config.dart`, and never let device locale override it when no saved preference exists.
- **Reasoning**: Ensures deterministic release builds (`en` or `fa`) while strictly honoring user-selected language preferences across updates and restarts.

## 3. Non-Destructive Language Storage in `daymark_settings_box`
- **Decision**: Store `app_language_code` in `daymark_settings_box` without incrementing `currentStorageVersion`.
- **Reasoning**: Preserves existing tasks, projects, and user display names without triggering a destructive migration.

## 4. Calendar System & Date Formatting
- **Decision**: Localize month names, weekday names, time periods, and numerals for `fa` while preserving Gregorian date storage and calendar grid semantics.
- **Reasoning**: Avoids silently altering date semantics or Hive serialization; Jalali calendar conversion can be evaluated separately if needed.

## 5. Offline-Safe Typography
- **Decision**: Retain local/system font fallback without remote font fetching.
- **Reasoning**: Guarantees 100% offline startup and rendering for both English and Persian scripts.
