import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/reminder_permission_status.dart';
import '../repositories/reminder_repository.dart';

class RequestReminderPermissions
    implements UseCase<ReminderPermissionInfo, NoParams> {
  const RequestReminderPermissions(this._repository);

  final ReminderRepository _repository;

  @override
  Future<Result<ReminderPermissionInfo>> call(NoParams params) {
    return _repository.requestPermissions();
  }
}
