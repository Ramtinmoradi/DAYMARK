import '../../../../core/error/error_mapper.dart';
import '../../../../core/result/result.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../datasources/dashboard_preferences_datasource.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  const DashboardRepositoryImpl(this._dataSource);

  final DashboardPreferencesDataSource _dataSource;

  @override
  Future<Result<bool>> areNotificationsRead() async {
    try {
      final read = await _dataSource.areNotificationsRead();
      return Success(read);
    } catch (e) {
      return ResultFailure(ErrorMapper.mapExceptionToFailure(e));
    }
  }

  @override
  Future<Result<void>> markNotificationsRead() async {
    try {
      await _dataSource.markNotificationsRead();
      return const Success(null);
    } catch (e) {
      return ResultFailure(ErrorMapper.mapExceptionToFailure(e));
    }
  }

  @override
  Future<Result<String?>> getAcknowledgedUpcomingSignature() async {
    try {
      final signature = await _dataSource.getAcknowledgedUpcomingSignature();
      return Success(signature);
    } catch (e) {
      return ResultFailure(ErrorMapper.mapExceptionToFailure(e));
    }
  }

  @override
  Future<Result<void>> saveAcknowledgedUpcomingSignature(
    String signature,
  ) async {
    try {
      await _dataSource.saveAcknowledgedUpcomingSignature(signature);
      return const Success(null);
    } catch (e) {
      return ResultFailure(ErrorMapper.mapExceptionToFailure(e));
    }
  }
}
