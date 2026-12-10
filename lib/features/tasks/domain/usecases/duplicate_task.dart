// ignore_for_file: prefer_initializing_formals
import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../profile/domain/repositories/profile_repository.dart';
import '../../../reminders/domain/usecases/sync_task_reminder.dart';
import '../entities/task_mutation_outcome.dart';
import '../enums/task_status.dart';
import '../repositories/task_repository.dart';

class DuplicateTaskParams extends Equatable {
  const DuplicateTaskParams({required this.taskId});

  final String taskId;

  @override
  List<Object?> get props => [taskId];
}

class DuplicateTask
    implements UseCase<TaskMutationOutcome, DuplicateTaskParams> {
  DuplicateTask(
    this._repository, {
    SyncTaskReminder? syncTaskReminder,
    ProfileRepository? profileRepository,
    Uuid? uuid,
  }) : _syncTaskReminder = syncTaskReminder,
       _profileRepository = profileRepository,
       _uuid = uuid ?? const Uuid();

  final TaskRepository _repository;
  final SyncTaskReminder? _syncTaskReminder;
  final ProfileRepository? _profileRepository;
  final Uuid _uuid;

  @override
  Future<Result<TaskMutationOutcome>> call(DuplicateTaskParams params) async {
    final existingResult = await _repository.getTaskById(params.taskId);
    if (existingResult.isFailure) {
      return ResultFailure(existingResult.failureOrNull!);
    }

    final task = existingResult.valueOrNull!;
    final today = DateTimeUtils.today();
    final duplicated = task.copyWith(
      id: 't_${_uuid.v4()}',
      title: '${task.title} (Copy)',
      status: TaskStatus.active,
      createdAt: today,
      updatedAt: today,
      subtasks: task.subtasks
          .map((s) => s.copyWith(id: 's_${_uuid.v4()}'))
          .toList(),
    );

    final createResult = await _repository.createTask(duplicated);
    if (createResult.isSuccess && _syncTaskReminder != null) {
      final created = createResult.valueOrNull!;
      final profileResult = await _profileRepository?.getProfile();
      final localeCode = profileResult?.valueOrNull?.languageCode ?? 'en';
      final reminderResult = await _syncTaskReminder(
        SyncTaskReminderParams(task: created, localeCode: localeCode),
      );
      return reminderResult.fold(
        onFailure: (failure) => Success(
          TaskMutationOutcome(task: created, reminderFailure: failure),
        ),
        onSuccess: (outcome) => Success(
          TaskMutationOutcome(task: created, reminderOutcome: outcome),
        ),
      );
    }
    return createResult.fold(
      onFailure: ResultFailure.new,
      onSuccess: (created) => Success(TaskMutationOutcome(task: created)),
    );
  }
}
