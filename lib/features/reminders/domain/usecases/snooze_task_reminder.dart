import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../tasks/domain/entities/task.dart';
import '../entities/reminder_schedule_result.dart';
import '../repositories/reminder_repository.dart';

class SnoozeTaskReminderParams extends Equatable {
  const SnoozeTaskReminderParams({
    required this.task,
    required this.localeCode,
  });

  final TaskEntity task;
  final String localeCode;

  @override
  List<Object?> get props => [task, localeCode];
}

class SnoozeTaskReminder
    implements UseCase<ReminderScheduleOutcome, SnoozeTaskReminderParams> {
  const SnoozeTaskReminder(this._repository);

  final ReminderRepository _repository;

  @override
  Future<Result<ReminderScheduleOutcome>> call(
    SnoozeTaskReminderParams params,
  ) {
    return _repository.snoozeTaskReminder(
      params.task,
      localeCode: params.localeCode,
    );
  }
}
