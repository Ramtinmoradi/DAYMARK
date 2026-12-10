import 'package:equatable/equatable.dart';

import '../../../domain/entities/task.dart';
import '../../../domain/enums/task_filter.dart';
import '../../../domain/enums/task_priority.dart';

sealed class TaskListEvent extends Equatable {
  const TaskListEvent();

  @override
  List<Object?> get props => [];
}

final class TaskListLoadedEvent extends TaskListEvent {
  const TaskListLoadedEvent();
}

final class TaskListTasksChanged extends TaskListEvent {
  const TaskListTasksChanged(this.tasks);

  final List<TaskEntity> tasks;

  @override
  List<Object?> get props => [tasks];
}

final class TaskListRefreshFailed extends TaskListEvent {
  const TaskListRefreshFailed(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

final class TaskListFilterChanged extends TaskListEvent {
  const TaskListFilterChanged(this.filter);

  final TaskFilter filter;

  @override
  List<Object?> get props => [filter];
}

final class TaskListSortToggled extends TaskListEvent {
  const TaskListSortToggled();
}

final class TaskListSearchChanged extends TaskListEvent {
  const TaskListSearchChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

final class TaskListPriorityFilterChanged extends TaskListEvent {
  const TaskListPriorityFilterChanged(this.priority);

  final TaskPriority? priority;

  @override
  List<Object?> get props => [priority];
}

final class TaskListFiltersReset extends TaskListEvent {
  const TaskListFiltersReset();
}

final class TaskListCompletionToggled extends TaskListEvent {
  const TaskListCompletionToggled({
    required this.taskId,
    required this.isCompleted,
  });

  final String taskId;
  final bool isCompleted;

  @override
  List<Object?> get props => [taskId, isCompleted];
}
