import 'package:equatable/equatable.dart';

import '../../../../projects/domain/entities/project.dart';
import '../../../domain/entities/task.dart';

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
    this.isErrorStatus = false,
  });

  final TaskEntity task;
  final List<ProjectEntity> projects;
  final String? statusMessage;
  final bool isErrorStatus;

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
    bool? isErrorStatus,
  }) {
    return TaskDetailLoaded(
      task: task ?? this.task,
      projects: projects ?? this.projects,
      statusMessage: clearStatusMessage
          ? null
          : (statusMessage ?? this.statusMessage),
      isErrorStatus: isErrorStatus ?? this.isErrorStatus,
    );
  }

  @override
  List<Object?> get props => [task, projects, statusMessage, isErrorStatus];
}

final class TaskDetailDeletedSuccess extends TaskDetailState {
  const TaskDetailDeletedSuccess();
}

final class TaskDetailError extends TaskDetailState {
  const TaskDetailError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
