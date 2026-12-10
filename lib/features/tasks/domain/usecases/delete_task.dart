// ignore_for_file: prefer_initializing_formals
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../reminders/domain/repositories/reminder_repository.dart';
import '../repositories/task_repository.dart';

class DeleteTaskParams extends Equatable {
  const DeleteTaskParams({required this.taskId});

  final String taskId;

  @override
  List<Object?> get props => [taskId];
}

class DeleteTask implements UseCase<void, DeleteTaskParams> {
  const DeleteTask(
    this._repository, {
    ReminderRepository? reminderRepository,
  }) : _reminderRepository = reminderRepository;

  final TaskRepository _repository;
  final ReminderRepository? _reminderRepository;

  @override
  Future<Result<void>> call(DeleteTaskParams params) async {
    if (params.taskId.trim().isEmpty) {
      return const ResultFailure(TaskNotFoundFailure());
    }
    final result = await _repository.deleteTask(params.taskId);
    if (result.isSuccess && _reminderRepository != null) {
      await _reminderRepository.cancelTaskReminder(params.taskId);
    }
    return result;
  }
}
