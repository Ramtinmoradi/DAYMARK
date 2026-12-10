import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/error_mapper.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../../../core/utils/date_time_utils.dart';
import '../../../../projects/domain/usecases/get_all_projects.dart';
import '../../../domain/entities/task.dart';
import '../../../domain/enums/task_filter.dart';
import '../../../domain/enums/task_priority.dart';
import '../../../domain/enums/task_sort.dart';
import '../../../domain/usecases/complete_task.dart';
import '../../../domain/usecases/filter_tasks.dart';
import '../../../domain/usecases/get_all_tasks.dart';
import '../../../domain/usecases/restore_task.dart';
import '../../../domain/usecases/watch_all_tasks.dart';
import 'task_list_event.dart';
import 'task_list_state.dart';

class TaskListBloc extends Bloc<TaskListEvent, TaskListState> {
  TaskListBloc({
    required this._getAllTasks,
    required this._filterTasks,
    required this._completeTask,
    required this._restoreTask,
    required this._getAllProjects,
    required WatchAllTasks watchAllTasks,
  }) : super(const TaskListInitial()) {
    on<TaskListLoadedEvent>(_onLoaded);
    on<TaskListFilterChanged>(_onFilterChanged);
    on<TaskListSortToggled>(_onSortToggled);
    on<TaskListSearchChanged>(_onSearchChanged);
    on<TaskListPriorityFilterChanged>(_onPriorityFilterChanged);
    on<TaskListFiltersReset>(_onFiltersReset);
    on<TaskListCompletionToggled>(_onCompletionToggled);
    on<TaskListTasksChanged>(_onTasksChanged);
    on<TaskListRefreshFailed>(_onRefreshFailed);
    _taskSubscription = watchAllTasks().listen(
      (tasks) => add(TaskListTasksChanged(tasks)),
      onError: (Object error, StackTrace stackTrace) {
        add(
          TaskListRefreshFailed(
            ErrorMapper.mapExceptionToFailure(error).message,
          ),
        );
      },
    );
  }

  final GetAllTasks _getAllTasks;
  final FilterTasks _filterTasks;
  final CompleteTask _completeTask;
  final RestoreTask _restoreTask;
  final GetAllProjects _getAllProjects;
  late final StreamSubscription<List<TaskEntity>> _taskSubscription;
  List<TaskEntity>? _latestTasks;
  int _reloadRevision = 0;

  TaskFilter _currentFilter = TaskFilter.all;
  TaskSort _currentSort = TaskSort.dueDate;
  String _currentQuery = '';
  TaskPriority? _currentPriority;

  Future<void> _onLoaded(
    TaskListLoadedEvent event,
    Emitter<TaskListState> emit,
  ) async {
    if (state is TaskListInitial) {
      emit(const TaskListLoading());
    }
    await _reloadAndEmit(emit, _latestTasks);
  }

  Future<void> _onFilterChanged(
    TaskListFilterChanged event,
    Emitter<TaskListState> emit,
  ) async {
    _currentFilter = event.filter;
    await _reloadAndEmit(emit, _latestTasks);
  }

  Future<void> _onSortToggled(
    TaskListSortToggled event,
    Emitter<TaskListState> emit,
  ) async {
    _currentSort = _currentSort == TaskSort.dueDate
        ? TaskSort.priority
        : TaskSort.dueDate;
    await _reloadAndEmit(emit, _latestTasks);
  }

  Future<void> _onSearchChanged(
    TaskListSearchChanged event,
    Emitter<TaskListState> emit,
  ) async {
    _currentQuery = event.query.trim();
    await _reloadAndEmit(emit, _latestTasks);
  }

  Future<void> _onPriorityFilterChanged(
    TaskListPriorityFilterChanged event,
    Emitter<TaskListState> emit,
  ) async {
    _currentPriority = event.priority;
    await _reloadAndEmit(emit, _latestTasks);
  }

  Future<void> _onFiltersReset(
    TaskListFiltersReset event,
    Emitter<TaskListState> emit,
  ) async {
    _currentFilter = TaskFilter.all;
    _currentQuery = '';
    _currentPriority = null;
    await _reloadAndEmit(emit, _latestTasks);
  }

  Future<void> _onCompletionToggled(
    TaskListCompletionToggled event,
    Emitter<TaskListState> emit,
  ) async {
    final current = state;
    final opResult = event.isCompleted
        ? await _completeTask(CompleteTaskParams(taskId: event.taskId))
        : await _restoreTask(RestoreTaskParams(taskId: event.taskId));

    if (opResult.isFailure) {
      if (current is TaskListLoaded) {
        emit(current.copyWith(operationError: opResult.failureOrNull?.message));
      } else {
        emit(TaskListError(opResult.failureOrNull!.message));
      }
      return;
    }
  }

  Future<void> _onTasksChanged(
    TaskListTasksChanged event,
    Emitter<TaskListState> emit,
  ) async {
    _latestTasks = event.tasks;
    await _reloadAndEmit(emit, event.tasks);
  }

  void _onRefreshFailed(
    TaskListRefreshFailed event,
    Emitter<TaskListState> emit,
  ) {
    final current = state;
    if (current is TaskListLoaded) {
      emit(current.copyWith(operationError: event.message));
    } else {
      emit(TaskListError(event.message));
    }
  }

  Future<void> _reloadAndEmit(
    Emitter<TaskListState> emit, [
    List<TaskEntity>? tasks,
  ]) async {
    final revision = ++_reloadRevision;
    List<TaskEntity> allTasks;
    if (tasks != null) {
      allTasks = tasks;
    } else {
      final allResult = await _getAllTasks(const NoParams());
      if (revision != _reloadRevision) return;
      if (allResult.isFailure) {
        emit(TaskListError(allResult.failureOrNull!.message));
        return;
      }
      allTasks = allResult.valueOrNull ?? const [];
      _latestTasks = allTasks;
    }

    final projectsResult = await _getAllProjects(const NoParams());
    if (revision != _reloadRevision) return;
    final projectNamesById = <String, String>{};
    if (projectsResult.isSuccess) {
      for (final p in projectsResult.valueOrNull!.projects) {
        projectNamesById[p.project.id] = p.project.name;
      }
    }

    final today = DateTimeUtils.today();
    final activeCount = allTasks.where((t) => !t.isCompleted).length;
    final upcomingCount = allTasks
        .where(
          (t) => !t.isCompleted && !DateTimeUtils.isBeforeDay(t.dueDate, today),
        )
        .length;
    final completedCount = allTasks.where((t) => t.isCompleted).length;

    final filteredResult = await _filterTasks(
      FilterTasksParams(
        filter: _currentFilter,
        sort: _currentSort,
        query: _currentQuery,
        priorityFilter: _currentPriority,
        projectNamesById: projectNamesById,
        referenceToday: today,
      ),
    );
    if (revision != _reloadRevision) return;

    filteredResult.fold(
      onFailure: (failure) => emit(TaskListError(failure.message)),
      onSuccess: (filtered) => emit(
        TaskListLoaded(
          tasks: filtered,
          allTasksCount: allTasks.length,
          activeCount: activeCount,
          upcomingCount: upcomingCount,
          completedCount: completedCount,
          filter: _currentFilter,
          sort: _currentSort,
          searchQuery: _currentQuery,
          priorityFilter: _currentPriority,
          projectNamesById: projectNamesById,
        ),
      ),
    );
  }

  @override
  Future<void> close() async {
    await _taskSubscription.cancel();
    return super.close();
  }
}
