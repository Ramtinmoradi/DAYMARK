/// Central build-time default language configuration for DAYMARK.
///
/// Change [defaultLanguageCode] before creating a release build to select the
/// initial language for new installations when no saved user preference exists.
///
/// Supported values: `'en'` (English) or `'fa'` (Persian).
/// - English release: `static const String defaultLanguageCode = 'en';`
/// - Persian release: `static const String defaultLanguageCode = 'fa';`
abstract final class AppBuildConfig {
  /// Supported values: `'en'` or `'fa'`.
  ///
  /// Change this value before creating a release
  /// to select the default language for new installations.
  static const String defaultLanguageCode = 'en';

  static const Set<String> supportedLanguageCodes = {'en', 'fa'};

  /// Validates [configured] and safely falls back to `'en'` if invalid.
  static String resolveDefaultLanguageCode([
    String configured = defaultLanguageCode,
  ]) {
    final normalized = configured.trim().toLowerCase();
    return supportedLanguageCodes.contains(normalized) ? normalized : 'en';
  }
}
