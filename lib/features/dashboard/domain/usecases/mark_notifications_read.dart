import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/dashboard_repository.dart';

class MarkNotificationsRead implements UseCase<void, NoParams> {
  const MarkNotificationsRead(this._repository);

  final DashboardRepository _repository;

  @override
  Future<Result<void>> call(NoParams params) {
    return _repository.markNotificationsRead();
  }
}
