import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/reminder_repository.dart';

class OpenReminderSettings implements UseCase<void, NoParams> {
  const OpenReminderSettings(this._repository);

  final ReminderRepository _repository;

  @override
  Future<Result<void>> call(NoParams params) {
    return _repository.openNotificationSettings();
  }
}
