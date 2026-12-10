// ignore_for_file: prefer_initializing_formals
import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../profile/domain/repositories/profile_repository.dart';
import '../../../reminders/domain/repositories/reminder_repository.dart';
import '../entities/task.dart';
import '../enums/task_status.dart';
import '../repositories/task_repository.dart';

class DuplicateTaskParams extends Equatable {
  const DuplicateTaskParams({required this.taskId});

  final String taskId;

  @override
  List<Object?> get props => [taskId];
}

class DuplicateTask implements UseCase<TaskEntity, DuplicateTaskParams> {
  DuplicateTask(
    this._repository, {
    ReminderRepository? reminderRepository,
    ProfileRepository? profileRepository,
    Uuid? uuid,
  }) : _reminderRepository = reminderRepository,
       _profileRepository = profileRepository,
       _uuid = uuid ?? const Uuid();

  final TaskRepository _repository;
  final ReminderRepository? _reminderRepository;
  final ProfileRepository? _profileRepository;
  final Uuid _uuid;

  @override
  Future<Result<TaskEntity>> call(DuplicateTaskParams params) async {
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
    if (createResult.isSuccess && _reminderRepository != null) {
      final created = createResult.valueOrNull!;
      final profileResult = await _profileRepository?.getProfile();
      final localeCode = profileResult?.valueOrNull?.languageCode ?? 'en';
      await _reminderRepository.syncTaskReminder(
        created,
        localeCode: localeCode,
      );
    }
    return createResult;
  }
}
