import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/reminder_repository.dart';

class CancelTaskReminderParams extends Equatable {
  const CancelTaskReminderParams({required this.taskId});

  final String taskId;

  @override
  List<Object?> get props => [taskId];
}

class CancelTaskReminder implements UseCase<void, CancelTaskReminderParams> {
  const CancelTaskReminder(this._repository);

  final ReminderRepository _repository;

  @override
  Future<Result<void>> call(CancelTaskReminderParams params) {
    return _repository.cancelTaskReminder(params.taskId);
  }
}
