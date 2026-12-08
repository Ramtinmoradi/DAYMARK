# DAYMARK — Data Flow

## Runtime Language Switching Flow

```
ProfilePage (tap English / فارسی)
  │
  ▼
AppLocaleCubit.changeLanguage(code)
  │
  ▼
SaveAppLanguage UseCase (validates 'en' | 'fa')
  │
  ▼
ProfileRepository.saveLanguageCode(code)
  │
  ▼
ProfileLocalDataSourceImpl.saveLanguageCode(code)
  │
  ▼
HiveLocalStorageImpl.writeString('daymark_settings_box', 'app_language_code', code)
  │
  ▼
AppLocaleCubit emits AppLocaleState(Locale(code))
  │
  ▼
MaterialApp.router rebuilds immediately with new AppLocalizations & TextDirection (RTL/LTR)
```

## Startup Language Resolution Flow

1. `HiveLocalStorageImpl.init()` opens boxes and runs any pending one-time migration.
2. `bootstrap.dart` calls `GetUserProfile`.
3. `ProfileLocalDataSourceImpl` checks `app_language_code` in `daymark_settings_box`; if absent/invalid, falls back to `AppBuildConfig.resolveDefaultLanguageCode()`.
4. `DaymarkApp` initializes `AppLocaleCubit` with the resolved `languageCode` before rendering the first frame.
