import '../../../../core/result/result.dart';

abstract interface class ReminderPreferencesRepository {
  Future<Result<int>> getSnoozeDurationMinutes();
  Future<Result<int>> saveSnoozeDurationMinutes(int minutes);
}
