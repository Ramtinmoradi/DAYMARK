// ignore_for_file: prefer_initializing_formals
import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../profile/domain/repositories/profile_repository.dart';
import '../../../reminders/domain/repositories/reminder_repository.dart';
import '../entities/task.dart';
import '../enums/task_status.dart';
import '../repositories/task_repository.dart';

class RestoreTaskParams extends Equatable {
  const RestoreTaskParams({required this.taskId});

  final String taskId;

  @override
  List<Object?> get props => [taskId];
}

class RestoreTask implements UseCase<TaskEntity, RestoreTaskParams> {
  const RestoreTask(
    this._repository, {
    ReminderRepository? reminderRepository,
    ProfileRepository? profileRepository,
  }) : _reminderRepository = reminderRepository,
       _profileRepository = profileRepository;

  final TaskRepository _repository;
  final ReminderRepository? _reminderRepository;
  final ProfileRepository? _profileRepository;

  @override
  Future<Result<TaskEntity>> call(RestoreTaskParams params) async {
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
    if (updateResult.isSuccess && _reminderRepository != null) {
      final restored = updateResult.valueOrNull!;
      final profileResult = await _profileRepository?.getProfile();
      final localeCode = profileResult?.valueOrNull?.languageCode ?? 'en';
      await _reminderRepository.syncTaskReminder(
        restored,
        localeCode: localeCode,
      );
    }
    return updateResult;
  }
}
