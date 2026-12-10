// ignore_for_file: prefer_initializing_formals
import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../profile/domain/repositories/profile_repository.dart';
import '../../../reminders/domain/repositories/reminder_repository.dart';
import '../entities/task.dart';
import '../enums/task_priority.dart';
import '../enums/task_status.dart';
import '../repositories/task_repository.dart';

class CreateTaskParams extends Equatable {
  const CreateTaskParams({
    required this.title,
    this.description = '',
    this.projectId,
    this.priority = TaskPriority.high,
    required this.dueDate,
    required this.dueTime,
    this.reminderEnabled = true,
    this.reminderOffsetMinutes = 30,
  });

  final String title;
  final String description;
  final String? projectId;
  final TaskPriority priority;
  final DateTime dueDate;
  final String dueTime;
  final bool reminderEnabled;
  final int reminderOffsetMinutes;

  @override
  List<Object?> get props => [
    title,
    description,
    projectId,
    priority,
    dueDate,
    dueTime,
    reminderEnabled,
    reminderOffsetMinutes,
  ];
}

class CreateTask implements UseCase<TaskEntity, CreateTaskParams> {
  CreateTask(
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
  Future<Result<TaskEntity>> call(CreateTaskParams params) async {
    final trimmedTitle = params.title.trim();
    if (trimmedTitle.isEmpty) {
      return const ResultFailure(
        ValidationFailure(
          'Please enter a task title before creating.',
          code: 'task_title_required',
        ),
      );
    }

    final today = DateTimeUtils.today();
    final normalizedProjectId =
        (params.projectId == null || params.projectId == 'unassigned')
        ? null
        : params.projectId;

    final task = TaskEntity(
      id: 't_${_uuid.v4()}',
      title: trimmedTitle,
      description: params.description.trim(),
      projectId: normalizedProjectId,
      priority: params.priority,
      status: TaskStatus.active,
      dueDate: DateTimeUtils.dateOnly(params.dueDate),
      dueTime: params.dueTime.trim(),
      reminderEnabled: params.reminderEnabled,
      reminderOffsetMinutes: params.reminderOffsetMinutes,
      createdAt: today,
      updatedAt: today,
      subtasks: const [],
    );

    final createResult = await _repository.createTask(task);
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
