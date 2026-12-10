// ignore_for_file: prefer_initializing_formals
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../profile/domain/repositories/profile_repository.dart';
import '../../../reminders/domain/usecases/sync_task_reminder.dart';
import '../entities/task.dart';
import '../entities/task_mutation_outcome.dart';
import '../repositories/task_repository.dart';

class UpdateTaskParams extends Equatable {
  const UpdateTaskParams({required this.task});

  final TaskEntity task;

  @override
  List<Object?> get props => [task];
}

class UpdateTask implements UseCase<TaskMutationOutcome, UpdateTaskParams> {
  const UpdateTask(
    this._repository, {
    SyncTaskReminder? syncTaskReminder,
    ProfileRepository? profileRepository,
  }) : _syncTaskReminder = syncTaskReminder,
       _profileRepository = profileRepository;

  final TaskRepository _repository;
  final SyncTaskReminder? _syncTaskReminder;
  final ProfileRepository? _profileRepository;

  @override
  Future<Result<TaskMutationOutcome>> call(UpdateTaskParams params) async {
    final trimmedTitle = params.task.title.trim();
    if (trimmedTitle.isEmpty) {
      return const ResultFailure(
        ValidationFailure(
          'Task title cannot be empty.',
          code: 'task_title_required',
        ),
      );
    }

    final updated = params.task.copyWith(
      title: trimmedTitle,
      description: params.task.description.trim(),
      dueDate: DateTimeUtils.dateOnly(params.task.dueDate),
      updatedAt: DateTimeUtils.today(),
    );

    final updateResult = await _repository.updateTask(updated);
    if (updateResult.isSuccess && _syncTaskReminder != null) {
      final saved = updateResult.valueOrNull!;
      final profileResult = await _profileRepository?.getProfile();
      final localeCode = profileResult?.valueOrNull?.languageCode ?? 'en';
      final reminderResult = await _syncTaskReminder(
        SyncTaskReminderParams(task: saved, localeCode: localeCode),
      );
      return reminderResult.fold(
        onFailure: (failure) =>
            Success(TaskMutationOutcome(task: saved, reminderFailure: failure)),
        onSuccess: (outcome) =>
            Success(TaskMutationOutcome(task: saved, reminderOutcome: outcome)),
      );
    }
    return updateResult.fold(
      onFailure: ResultFailure.new,
      onSuccess: (saved) => Success(TaskMutationOutcome(task: saved)),
    );
  }
}
