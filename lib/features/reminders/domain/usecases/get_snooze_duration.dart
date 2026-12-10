import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/reminder_preferences_repository.dart';

class GetSnoozeDuration implements UseCase<int, NoParams> {
  const GetSnoozeDuration(this._repository);

  final ReminderPreferencesRepository _repository;

  @override
  Future<Result<int>> call(NoParams params) {
    return _repository.getSnoozeDurationMinutes();
  }
}
