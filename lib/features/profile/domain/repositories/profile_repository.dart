import '../../../../core/result/result.dart';
import '../entities/user_profile.dart';

abstract interface class ProfileRepository {
  Future<Result<UserProfile>> getProfile();
  Future<Result<UserProfile>> saveDisplayName(String displayName);
  Future<Result<void>> skipOnboarding();
  Future<Result<UserProfile>> saveLanguageCode(String languageCode);
}
