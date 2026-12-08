import 'package:equatable/equatable.dart';

import '../../../domain/entities/task.dart';
import '../../../domain/enums/task_filter.dart';
import '../../../domain/enums/task_priority.dart';
import '../../../domain/enums/task_sort.dart';

sealed class TaskListState extends Equatable {
  const TaskListState();

  @override
  List<Object?> get props => [];
}

final class TaskListInitial extends TaskListState {
  const TaskListInitial();
}

final class TaskListLoading extends TaskListState {
  const TaskListLoading();
}

final class TaskListLoaded extends TaskListState {
  const TaskListLoaded({
    required this.tasks,
    required this.allTasksCount,
    required this.activeCount,
    required this.upcomingCount,
    required this.completedCount,
    required this.filter,
    required this.sort,
    required this.searchQuery,
    required this.projectNamesById,
    this.priorityFilter,
    this.operationError,
  });

  final List<TaskEntity> tasks;
  final int allTasksCount;
  final int activeCount;
  final int upcomingCount;
  final int completedCount;
  final TaskFilter filter;
  final TaskSort sort;
  final String searchQuery;
  final TaskPriority? priorityFilter;
  final Map<String, String> projectNamesById;
  final String? operationError;

  bool get isEmpty => tasks.isEmpty;

  TaskListLoaded copyWith({
    List<TaskEntity>? tasks,
    int? allTasksCount,
    int? activeCount,
    int? upcomingCount,
    int? completedCount,
    TaskFilter? filter,
    TaskSort? sort,
    String? searchQuery,
    TaskPriority? priorityFilter,
    bool clearPriorityFilter = false,
    Map<String, String>? projectNamesById,
    String? operationError,
    bool clearOperationError = false,
  }) {
    return TaskListLoaded(
      tasks: tasks ?? this.tasks,
      allTasksCount: allTasksCount ?? this.allTasksCount,
      activeCount: activeCount ?? this.activeCount,
      upcomingCount: upcomingCount ?? this.upcomingCount,
      completedCount: completedCount ?? this.completedCount,
      filter: filter ?? this.filter,
      sort: sort ?? this.sort,
      searchQuery: searchQuery ?? this.searchQuery,
      priorityFilter: clearPriorityFilter
          ? null
          : (priorityFilter ?? this.priorityFilter),
      projectNamesById: projectNamesById ?? this.projectNamesById,
      operationError:
          clearOperationError ? null : (operationError ?? this.operationError),
    );
  }

  @override
  List<Object?> get props => [
        tasks,
        allTasksCount,
        activeCount,
        upcomingCount,
        completedCount,
        filter,
        sort,
        searchQuery,
        priorityFilter,
        projectNamesById,
        operationError,
      ];
}

final class TaskListError extends TaskListState {
  const TaskListError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
