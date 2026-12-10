// ignore_for_file: prefer_initializing_formals
import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../profile/domain/repositories/profile_repository.dart';
import '../../../reminders/domain/usecases/sync_task_reminder.dart';
import '../entities/task_mutation_outcome.dart';
import '../enums/task_status.dart';
import '../repositories/task_repository.dart';

class RestoreTaskParams extends Equatable {
  const RestoreTaskParams({required this.taskId});

  final String taskId;

  @override
  List<Object?> get props => [taskId];
}

class RestoreTask implements UseCase<TaskMutationOutcome, RestoreTaskParams> {
  const RestoreTask(
    this._repository, {
    SyncTaskReminder? syncTaskReminder,
    ProfileRepository? profileRepository,
  }) : _syncTaskReminder = syncTaskReminder,
       _profileRepository = profileRepository;

  final TaskRepository _repository;
  final SyncTaskReminder? _syncTaskReminder;
  final ProfileRepository? _profileRepository;

  @override
  Future<Result<TaskMutationOutcome>> call(RestoreTaskParams params) async {
    final existingResult = await _repository.getTaskById(params.taskId);
    if (existingResult.isFailure) {
      return ResultFailure(existingResult.failureOrNull!);
    }

    final task = existingResult.valueOrNull!;
    final updated = task.copyWith(
      status: TaskStatus.active,
      updatedAt: DateTimeUtils.today(),
    );
    final updateResult = await _repository.updateTask(updated);
    if (updateResult.isSuccess && _syncTaskReminder != null) {
      final restored = updateResult.valueOrNull!;
      final profileResult = await _profileRepository?.getProfile();
      final localeCode = profileResult?.valueOrNull?.languageCode ?? 'en';
      final reminderResult = await _syncTaskReminder(
        SyncTaskReminderParams(task: restored, localeCode: localeCode),
      );
      return reminderResult.fold(
        onFailure: (failure) => Success(
          TaskMutationOutcome(task: restored, reminderFailure: failure),
        ),
        onSuccess: (outcome) => Success(
          TaskMutationOutcome(task: restored, reminderOutcome: outcome),
        ),
      );
    }
    return updateResult.fold(
      onFailure: ResultFailure.new,
      onSuccess: (restored) => Success(TaskMutationOutcome(task: restored)),
    );
  }
}
