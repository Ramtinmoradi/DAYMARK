import '../../../../config/app_build_config.dart';
import '../../../../core/storage/local_storage.dart';
import '../../../../core/storage/storage_keys.dart';
import '../../domain/entities/user_profile.dart';

abstract interface class ProfileLocalDataSource {
  Future<UserProfile> getProfile();
  Future<UserProfile> saveDisplayName(String displayName);
  Future<void> skipOnboarding();
  Future<UserProfile> saveLanguageCode(String languageCode);
}

class ProfileLocalDataSourceImpl implements ProfileLocalDataSource {
  const ProfileLocalDataSourceImpl(
    this._storage, {
    this._buildDefaultLanguageCode,
  });

  final LocalStorage _storage;
  final String? _buildDefaultLanguageCode;

  String _resolveLanguageCode(String? savedCode) {
    if (savedCode != null) {
      final normalized = savedCode.trim().toLowerCase();
      if (AppBuildConfig.supportedLanguageCodes.contains(normalized)) {
        return normalized;
      }
    }
    return AppBuildConfig.resolveDefaultLanguageCode(
      _buildDefaultLanguageCode ?? AppBuildConfig.defaultLanguageCode,
    );
  }

  @override
  Future<UserProfile> getProfile() async {
    final name = await _storage.readString(
      StorageKeys.settingsBox,
      StorageKeys.displayNameKey,
    );
    final onboarded = await _storage.readBool(
      StorageKeys.settingsBox,
      StorageKeys.profileOnboardingCompletedKey,
    );
    final savedLanguage = await _storage.readString(
      StorageKeys.settingsBox,
      StorageKeys.appLanguageCodeKey,
    );
    final normalizedName = (name != null && name.trim().isNotEmpty)
        ? name.trim()
        : null;
    return UserProfile(
      displayName: normalizedName,
      hasCompletedOnboarding: onboarded ?? false,
      languageCode: _resolveLanguageCode(savedLanguage),
    );
  }

  @override
  Future<UserProfile> saveDisplayName(String displayName) async {
    final trimmed = displayName.trim();
    await _storage.writeString(
      StorageKeys.settingsBox,
      StorageKeys.displayNameKey,
      trimmed,
    );
    await _storage.writeBool(
      StorageKeys.settingsBox,
      StorageKeys.profileOnboardingCompletedKey,
      true,
    );
    final savedLanguage = await _storage.readString(
      StorageKeys.settingsBox,
      StorageKeys.appLanguageCodeKey,
    );
    return UserProfile(
      displayName: trimmed,
      hasCompletedOnboarding: true,
      languageCode: _resolveLanguageCode(savedLanguage),
    );
  }

  @override
  Future<void> skipOnboarding() async {
    await _storage.writeBool(
      StorageKeys.settingsBox,
      StorageKeys.profileOnboardingCompletedKey,
      true,
    );
  }

  @override
  Future<UserProfile> saveLanguageCode(String languageCode) async {
    final normalized = languageCode.trim().toLowerCase();
    await _storage.writeString(
      StorageKeys.settingsBox,
      StorageKeys.appLanguageCodeKey,
      normalized,
    );
    return getProfile();
  }
}
