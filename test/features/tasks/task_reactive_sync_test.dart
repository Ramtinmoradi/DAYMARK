import 'dart:async';
import 'dart:io';

import 'package:daymark/core/result/result.dart';
import 'package:daymark/core/storage/local_storage.dart';
import 'package:daymark/core/usecase/usecase.dart';
import 'package:daymark/features/dashboard/domain/entities/dashboard_summary.dart';
import 'package:daymark/features/dashboard/domain/usecases/get_dashboard_summary.dart';
import 'package:daymark/features/dashboard/domain/usecases/mark_notifications_read.dart';
import 'package:daymark/features/dashboard/presentation/bloc/dashboard_bloc.dart';
import 'package:daymark/features/dashboard/presentation/bloc/dashboard_event.dart';
import 'package:daymark/features/dashboard/presentation/bloc/dashboard_state.dart';
import 'package:daymark/features/projects/domain/usecases/get_all_projects.dart';
import 'package:daymark/features/tasks/data/datasources/task_local_datasource_impl.dart';
import 'package:daymark/features/tasks/data/repositories/task_repository_impl.dart';
import 'package:daymark/features/tasks/domain/entities/task.dart';
import 'package:daymark/features/tasks/domain/enums/task_filter.dart';
import 'package:daymark/features/tasks/domain/enums/task_priority.dart';
import 'package:daymark/features/tasks/domain/enums/task_sort.dart';
import 'package:daymark/features/tasks/domain/enums/task_status.dart';
import 'package:daymark/features/tasks/domain/usecases/complete_task.dart';
import 'package:daymark/features/tasks/domain/usecases/filter_tasks.dart';
import 'package:daymark/features/tasks/domain/usecases/get_all_tasks.dart';
import 'package:daymark/features/tasks/domain/usecases/restore_task.dart';
import 'package:daymark/features/tasks/domain/usecases/watch_all_tasks.dart';
import 'package:daymark/features/tasks/presentation/bloc/task_list/task_list_bloc.dart';
import 'package:daymark/features/tasks/presentation/bloc/task_list/task_list_event.dart';
import 'package:daymark/features/tasks/presentation/bloc/task_list/task_list_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetAllTasks extends Mock implements GetAllTasks {}

class _MockFilterTasks extends Mock implements FilterTasks {}

class _MockCompleteTask extends Mock implements CompleteTask {}

class _MockRestoreTask extends Mock implements RestoreTask {}

class _MockGetAllProjects extends Mock implements GetAllProjects {}

class _MockWatchAllTasks extends Mock implements WatchAllTasks {}

class _MockGetDashboardSummary extends Mock implements GetDashboardSummary {}

class _MockMarkNotificationsRead extends Mock
    implements MarkNotificationsRead {}

void main() {
  TaskEntity task({
    String id = 't_1',
    TaskStatus status = TaskStatus.active,
    DateTime? dueDate,
  }) {
    final date = dueDate ?? DateTime(2026, 12, 10);
    return TaskEntity(
      id: id,
      title: 'Task $id',
      description: '',
      projectId: null,
      priority: TaskPriority.high,
      status: status,
      dueDate: date,
      dueTime: '10:00',
      reminderEnabled: true,
      reminderOffsetMinutes: 30,
      createdAt: date,
      updatedAt: date,
      subtasks: const [],
    );
  }

  group('task observation', () {
    late Directory tempDir;
    late LocalStorage storage;
    late TaskRepositoryImpl repository;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('daymark_task_stream_');
      Hive.init(tempDir.path);
      storage = HiveLocalStorageImpl(hive: Hive, skipFlutterInit: true);
      await storage.init();
      repository = TaskRepositoryImpl(TaskLocalDataSourceImpl(storage));
    });

    tearDown(() async {
      await Hive.close();
      if (tempDir.existsSync()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('emits create, update, completion, restore, and delete', () async {
      final snapshots = <List<TaskEntity>>[];
      final subscription = repository.watchAllTasks().listen(snapshots.add);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(snapshots.last, isEmpty);

      await repository.createTask(task());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(snapshots.last.single.id, 't_1');

      await repository.updateTask(task(status: TaskStatus.completed));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(snapshots.last.single.isCompleted, isTrue);

      await repository.updateTask(task());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(snapshots.last.single.isCompleted, isFalse);

      await repository.deleteTask('t_1');
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(snapshots.last, isEmpty);

      await subscription.cancel();
    });
  });

  test(
    'Dashboard and Task List share one task stream and preserve UI state',
    () async {
      final streamController = StreamController<List<TaskEntity>>.broadcast();
      final getAllTasks = _MockGetAllTasks();
      final filterTasks = _MockFilterTasks();
      final completeTask = _MockCompleteTask();
      final restoreTask = _MockRestoreTask();
      final getAllProjects = _MockGetAllProjects();
      final watchAllTasks = _MockWatchAllTasks();
      final getDashboardSummary = _MockGetDashboardSummary();
      final markNotificationsRead = _MockMarkNotificationsRead();

      registerFallbackValue(const NoParams());
      registerFallbackValue(
        const FilterTasksParams(
          filter: TaskFilter.all,
          sort: TaskSort.dueDate,
          query: '',
        ),
      );
      registerFallbackValue(const GetDashboardSummaryParams());

      when(() => watchAllTasks()).thenAnswer((_) => streamController.stream);
      when(() => getAllTasks(any()))
          .thenAnswer((_) async => const Success(<TaskEntity>[]));
      when(() => getAllProjects(any())).thenAnswer(
        (_) async => const Success(
          ProjectsOverviewData(
            projects: [],
            totalTasks: 0,
            completedTasks: 0,
            overallProgressPercent: 0,
          ),
        ),
      );
      when(() => filterTasks(any()))
          .thenAnswer((_) async => const Success(<TaskEntity>[]));
      when(() => getDashboardSummary(any())).thenAnswer((invocation) async {
        final params =
            invocation.positionalArguments.single as GetDashboardSummaryParams;
        final tasks = params.tasks ?? const <TaskEntity>[];
        return Success(
          DashboardSummary(
            referenceDate: DateTime(2026, 12, 10),
            todayTasks: tasks,
            completedCount: 0,
            totalCount: tasks.length,
            progressPercent: 0,
            remainingCount: tasks.length,
            nextActiveTask: tasks.isNotEmpty ? tasks.first : null,
            upcomingDeadlines: const [],
            urgentNotifications: const [],
            notificationsRead: true,
            projectNamesById: const {},
          ),
        );
      });

      final taskListBloc = TaskListBloc(
        getAllTasks: getAllTasks,
        filterTasks: filterTasks,
        completeTask: completeTask,
        restoreTask: restoreTask,
        getAllProjects: getAllProjects,
        watchAllTasks: watchAllTasks,
      );
      final dashboardBloc = DashboardBloc(
        getDashboardSummary: getDashboardSummary,
        completeTask: completeTask,
        restoreTask: restoreTask,
        markNotificationsRead: markNotificationsRead,
        watchAllTasks: watchAllTasks,
      );

      taskListBloc.add(const TaskListLoadedEvent());
      dashboardBloc.add(const DashboardLoadedEvent());
      await Future<void>.delayed(Duration.zero);
      expect(streamController.hasListener, isTrue);

      taskListBloc.add(const TaskListFilterChanged(TaskFilter.completed));
      taskListBloc.add(const TaskListSortToggled());
      taskListBloc.add(const TaskListPriorityFilterChanged(TaskPriority.high));
      taskListBloc.add(const TaskListSearchChanged('needle'));
      await Future<void>.delayed(Duration.zero);

      streamController.add([
        task(),
        task(id: 't_2', status: TaskStatus.completed),
      ]);
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(taskListBloc.state, isA<TaskListLoaded>());
      final taskListState = taskListBloc.state as TaskListLoaded;
      expect(taskListState.filter, TaskFilter.completed);
      expect(taskListState.sort, TaskSort.priority);
      expect(taskListState.priorityFilter, TaskPriority.high);
      expect(taskListState.searchQuery, 'needle');
      expect(taskListState.allTasksCount, 2);

      expect(dashboardBloc.state, isA<DashboardLoaded>());
      final dashboardState = dashboardBloc.state as DashboardLoaded;
      expect(dashboardState.summary.totalCount, 2);

      await taskListBloc.close();
      expect(streamController.hasListener, isTrue);
      await dashboardBloc.close();
      expect(streamController.hasListener, isFalse);
      await streamController.close();
    },
  );
}
