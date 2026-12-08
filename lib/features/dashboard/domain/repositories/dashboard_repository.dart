import '../../../../core/result/result.dart';

abstract interface class DashboardRepository {
  Future<Result<bool>> areNotificationsRead();
  Future<Result<void>> markNotificationsRead();
}
