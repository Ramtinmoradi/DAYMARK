// ignore_for_file: prefer_initializing_formals
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../profile/domain/repositories/profile_repository.dart';
import '../../../reminders/domain/repositories/reminder_repository.dart';
import '../entities/task.dart';
import '../repositories/task_repository.dart';

class UpdateTaskParams extends Equatable {
  const UpdateTaskParams({required this.task});

  final TaskEntity task;

  @override
  List<Object?> get props => [task];
}

class UpdateTask implements UseCase<TaskEntity, UpdateTaskParams> {
  const UpdateTask(
    this._repository, {
    ReminderRepository? reminderRepository,
    ProfileRepository? profileRepository,
  }) : _reminderRepository = reminderRepository,
       _profileRepository = profileRepository;

  final TaskRepository _repository;
  final ReminderRepository? _reminderRepository;
  final ProfileRepository? _profileRepository;

  @override
  Future<Result<TaskEntity>> call(UpdateTaskParams params) async {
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
    if (updateResult.isSuccess && _reminderRepository != null) {
      final saved = updateResult.valueOrNull!;
      final profileResult = await _profileRepository?.getProfile();
      final localeCode = profileResult?.valueOrNull?.languageCode ?? 'en';
      await _reminderRepository.syncTaskReminder(
        saved,
        localeCode: localeCode,
      );
    }
    return updateResult;
  }
}
