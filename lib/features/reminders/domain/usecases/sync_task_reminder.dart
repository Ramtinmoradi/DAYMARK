import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../tasks/domain/entities/task.dart';
import '../entities/reminder_schedule_result.dart';
import '../repositories/reminder_repository.dart';

class SyncTaskReminderParams extends Equatable {
  const SyncTaskReminderParams({
    required this.task,
    required this.localeCode,
  });

  final TaskEntity task;
  final String localeCode;

  @override
  List<Object?> get props => [task, localeCode];
}

class SyncTaskReminder
    implements UseCase<ReminderScheduleOutcome, SyncTaskReminderParams> {
  const SyncTaskReminder(this._repository);

  final ReminderRepository _repository;

  @override
  Future<Result<ReminderScheduleOutcome>> call(SyncTaskReminderParams params) {
    return _repository.syncTaskReminder(
      params.task,
      localeCode: params.localeCode,
    );
  }
}
