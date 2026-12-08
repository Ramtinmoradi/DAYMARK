import '../../../../core/error/error_mapper.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_local_datasource.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  const ProfileRepositoryImpl(this._dataSource);

  final ProfileLocalDataSource _dataSource;

  @override
  Future<Result<UserProfile>> getProfile() async {
    try {
      final profile = await _dataSource.getProfile();
      return Success(profile);
    } catch (e) {
      return ResultFailure(ErrorMapper.mapExceptionToFailure(e));
    }
  }

  @override
  Future<Result<UserProfile>> saveDisplayName(String displayName) async {
    try {
      final profile = await _dataSource.saveDisplayName(displayName);
      return Success(profile);
    } catch (e) {
      return ResultFailure(ErrorMapper.mapExceptionToFailure(e));
    }
  }

  @override
  Future<Result<void>> skipOnboarding() async {
    try {
      await _dataSource.skipOnboarding();
      return const Success(null);
    } catch (e) {
      return ResultFailure(ErrorMapper.mapExceptionToFailure(e));
    }
  }

  @override
  Future<Result<UserProfile>> saveLanguageCode(String languageCode) async {
    try {
      final profile = await _dataSource.saveLanguageCode(languageCode);
      return Success(profile);
    } catch (e) {
      return ResultFailure(ErrorMapper.mapExceptionToFailure(e));
    }
  }
}
