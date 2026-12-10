import 'package:equatable/equatable.dart';

import '../../../../projects/domain/entities/project.dart';
import '../../../../reminders/domain/entities/reminder_schedule_result.dart';
import '../../../domain/entities/task.dart';

enum TaskDetailStatusCode {
  taskMarkedComplete,
  taskRestoredActive,
  taskUpdated,
  taskDuplicated,
  subtaskAdded,
}

sealed class TaskDetailState extends Equatable {
  const TaskDetailState();

  @override
  List<Object?> get props => [];
}

final class TaskDetailInitial extends TaskDetailState {
  const TaskDetailInitial();
}

final class TaskDetailLoading extends TaskDetailState {
  const TaskDetailLoading();
}

final class TaskDetailNotFound extends TaskDetailState {
  const TaskDetailNotFound([
    this.message =
        'The requested task could not be found or may have been deleted.',
  ]);

  final String message;

  @override
  List<Object?> get props => [message];
}

final class TaskDetailLoaded extends TaskDetailState {
  const TaskDetailLoaded({
    required this.task,
    required this.projects,
    this.statusMessage,
    this.statusCode,
    this.isErrorStatus = false,
    this.reminderScheduleStatus,
  });

  final TaskEntity task;
  final List<ProjectEntity> projects;
  final String? statusMessage;
  final TaskDetailStatusCode? statusCode;
  final bool isErrorStatus;
  final ReminderScheduleStatus? reminderScheduleStatus;

  String get projectName {
    if (task.projectId == null) return 'Unassigned';
    for (final p in projects) {
      if (p.id == task.projectId) return p.name;
    }
    return 'Unassigned';
  }

  TaskDetailLoaded copyWith({
    TaskEntity? task,
    List<ProjectEntity>? projects,
    String? statusMessage,
    bool clearStatusMessage = false,
    TaskDetailStatusCode? statusCode,
    bool clearStatusCode = false,
    bool? isErrorStatus,
    ReminderScheduleStatus? reminderScheduleStatus,
    bool clearReminderScheduleStatus = false,
  }) {
    return TaskDetailLoaded(
      task: task ?? this.task,
      projects: projects ?? this.projects,
      statusMessage: clearStatusMessage
          ? null
          : (statusMessage ?? this.statusMessage),
      statusCode: clearStatusCode ? null : (statusCode ?? this.statusCode),
      isErrorStatus: isErrorStatus ?? this.isErrorStatus,
      reminderScheduleStatus: clearReminderScheduleStatus
          ? null
          : (reminderScheduleStatus ?? this.reminderScheduleStatus),
    );
  }

  @override
  List<Object?> get props => [
    task,
    projects,
    statusMessage,
    statusCode,
    isErrorStatus,
    reminderScheduleStatus,
  ];
}

final class TaskDetailDeletedSuccess extends TaskDetailState {
  const TaskDetailDeletedSuccess({this.reminderFailureMessage});

  final String? reminderFailureMessage;

  @override
  List<Object?> get props => [reminderFailureMessage];
}

final class TaskDetailError extends TaskDetailState {
  const TaskDetailError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
