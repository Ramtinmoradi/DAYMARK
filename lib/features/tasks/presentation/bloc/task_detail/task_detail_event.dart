import 'package:equatable/equatable.dart';

import '../../../domain/entities/task.dart';

sealed class TaskDetailEvent extends Equatable {
  const TaskDetailEvent();

  @override
  List<Object?> get props => [];
}

final class TaskDetailLoadedEvent extends TaskDetailEvent {
  const TaskDetailLoadedEvent(this.taskId);

  final String taskId;

  @override
  List<Object?> get props => [taskId];
}

final class TaskDetailCompletionToggled extends TaskDetailEvent {
  const TaskDetailCompletionToggled();
}

final class TaskDetailUpdated extends TaskDetailEvent {
  const TaskDetailUpdated(this.task);

  final TaskEntity task;

  @override
  List<Object?> get props => [task];
}

final class TaskDetailDuplicated extends TaskDetailEvent {
  const TaskDetailDuplicated();
}

final class TaskDetailDeleted extends TaskDetailEvent {
  const TaskDetailDeleted();
}

final class TaskDetailSubtaskAdded extends TaskDetailEvent {
  const TaskDetailSubtaskAdded(this.title);

  final String title;

  @override
  List<Object?> get props => [title];
}

final class TaskDetailSubtaskToggled extends TaskDetailEvent {
  const TaskDetailSubtaskToggled({
    required this.subtaskId,
    required this.isDone,
  });

  final String subtaskId;
  final bool isDone;

  @override
  List<Object?> get props => [subtaskId, isDone];
}

final class TaskDetailSubtaskDeleted extends TaskDetailEvent {
  const TaskDetailSubtaskDeleted(this.subtaskId);

  final String subtaskId;

  @override
  List<Object?> get props => [subtaskId];
}
