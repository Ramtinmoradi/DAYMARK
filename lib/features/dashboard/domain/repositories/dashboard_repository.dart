import '../../../../core/result/result.dart';

abstract interface class DashboardRepository {
  Future<Result<bool>> areNotificationsRead();
  Future<Result<void>> markNotificationsRead();
  Future<Result<String?>> getAcknowledgedUpcomingSignature();
  Future<Result<void>> saveAcknowledgedUpcomingSignature(String signature);
}
