// ignore_for_file: prefer_initializing_formals
import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../reminders/domain/repositories/reminder_repository.dart';
import '../entities/task.dart';
import '../enums/task_status.dart';
import '../repositories/task_repository.dart';

class CompleteTaskParams extends Equatable {
  const CompleteTaskParams({required this.taskId});

  final String taskId;

  @override
  List<Object?> get props => [taskId];
}

class CompleteTask implements UseCase<TaskEntity, CompleteTaskParams> {
  const CompleteTask(
    this._repository, {
    ReminderRepository? reminderRepository,
  }) : _reminderRepository = reminderRepository;

  final TaskRepository _repository;
  final ReminderRepository? _reminderRepository;

  @override
  Future<Result<TaskEntity>> call(CompleteTaskParams params) async {
    final existingResult = await _repository.getTaskById(params.taskId);
    if (existingResult.isFailure) {
      return ResultFailure(existingResult.failureOrNull!);
    }

    final task = existingResult.valueOrNull!;
    final updated = task.copyWith(
      status: TaskStatus.completed,
      updatedAt: DateTimeUtils.today(),
    );
    final updateResult = await _repository.updateTask(updated);
    if (updateResult.isSuccess && _reminderRepository != null) {
      await _reminderRepository.cancelTaskReminder(task.id);
    }
    return updateResult;
  }
}
