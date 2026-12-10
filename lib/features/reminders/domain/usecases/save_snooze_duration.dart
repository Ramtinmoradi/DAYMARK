import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/reminder_preferences_repository.dart';

class SaveSnoozeDurationParams extends Equatable {
  const SaveSnoozeDurationParams(this.minutes);

  final int minutes;

  @override
  List<Object?> get props => [minutes];
}

class SaveSnoozeDuration implements UseCase<int, SaveSnoozeDurationParams> {
  const SaveSnoozeDuration(this._repository);

  final ReminderPreferencesRepository _repository;

  @override
  Future<Result<int>> call(SaveSnoozeDurationParams params) {
    return _repository.saveSnoozeDurationMinutes(params.minutes);
  }
}
