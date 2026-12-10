import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/reminder_repository.dart';

class HasPromptedForReminderPermissions implements UseCase<bool, NoParams> {
  const HasPromptedForReminderPermissions(this._repository);

  final ReminderRepository _repository;

  @override
  Future<Result<bool>> call(NoParams params) {
    return _repository.hasPromptedForPermission();
  }
}
