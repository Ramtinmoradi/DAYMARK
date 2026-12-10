import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/reminder_permission_status.dart';
import '../repositories/reminder_repository.dart';

class GetReminderPermissionStatus
    implements UseCase<ReminderPermissionInfo, NoParams> {
  const GetReminderPermissionStatus(this._repository);

  final ReminderRepository _repository;

  @override
  Future<Result<ReminderPermissionInfo>> call(NoParams params) {
    return _repository.getPermissionStatus();
  }
}
