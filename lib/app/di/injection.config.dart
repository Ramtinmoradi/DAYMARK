import 'package:get_it/get_it.dart';

import '../../core/network/network_info.dart';
import '../../core/storage/local_storage.dart';
import '../../features/calendar/domain/usecases/get_tasks_for_calendar_date.dart';
import '../../features/calendar/domain/usecases/get_tasks_for_calendar_month.dart';
import '../../features/calendar/presentation/bloc/calendar_bloc.dart';
import '../../features/dashboard/data/datasources/dashboard_preferences_datasource.dart';
import '../../features/dashboard/data/repositories/dashboard_repository_impl.dart';
import '../../features/dashboard/domain/repositories/dashboard_repository.dart';
import '../../features/dashboard/domain/usecases/get_dashboard_summary.dart';
import '../../features/dashboard/domain/usecases/get_upcoming_deadlines.dart';
import '../../features/dashboard/domain/usecases/mark_notifications_read.dart';
import '../../features/dashboard/presentation/bloc/dashboard_bloc.dart';
import '../../features/projects/data/datasources/project_local_datasource.dart';
import '../../features/projects/data/datasources/project_local_datasource_impl.dart';
import '../../features/projects/data/repositories/project_repository_impl.dart';
import '../../features/projects/domain/repositories/project_repository.dart';
import '../../features/projects/domain/usecases/create_project.dart';
import '../../features/projects/domain/usecases/delete_project.dart';
import '../../features/projects/domain/usecases/get_all_projects.dart';
import '../../features/projects/domain/usecases/get_project_details.dart';
import '../../features/projects/domain/usecases/update_project.dart';
import '../../features/projects/presentation/bloc/project_bloc.dart';
import '../../features/tasks/data/datasources/task_local_datasource.dart';
import '../../features/tasks/data/datasources/task_local_datasource_impl.dart';
import '../../features/tasks/data/repositories/task_repository_impl.dart';
import '../../features/tasks/domain/repositories/task_repository.dart';
import '../../features/tasks/domain/usecases/add_subtask.dart';
import '../../features/tasks/domain/usecases/complete_task.dart';
import '../../features/tasks/domain/usecases/create_task.dart';
import '../../features/tasks/domain/usecases/delete_subtask.dart';
import '../../features/tasks/domain/usecases/delete_task.dart';
import '../../features/tasks/domain/usecases/duplicate_task.dart';
import '../../features/tasks/domain/usecases/filter_tasks.dart';
import '../../features/tasks/domain/usecases/get_all_tasks.dart';
import '../../features/tasks/domain/usecases/get_task_by_id.dart';
import '../../features/tasks/domain/usecases/get_tasks_by_date.dart';
import '../../features/tasks/domain/usecases/restore_task.dart';
import '../../features/tasks/domain/usecases/search_tasks.dart';
import '../../features/tasks/domain/usecases/update_subtask.dart';
import '../../features/tasks/domain/usecases/update_task.dart';
import '../../features/tasks/presentation/bloc/create_task/create_task_bloc.dart';
import '../../features/tasks/presentation/bloc/task_detail/task_detail_bloc.dart';
import '../../features/tasks/presentation/bloc/task_list/task_list_bloc.dart';

Future<void> initGetItDependencies(GetIt sl) async {
  // Core
  sl.registerLazySingleton<NetworkInfo>(() => const LocalOnlyNetworkInfo());
  final localStorage = HiveLocalStorageImpl();
  await localStorage.init();
  sl.registerSingleton<LocalStorage>(localStorage);

  // Data Sources
  sl.registerLazySingleton<TaskLocalDataSource>(
    () => TaskLocalDataSourceImpl(sl<LocalStorage>()),
  );
  sl.registerLazySingleton<ProjectLocalDataSource>(
    () => ProjectLocalDataSourceImpl(sl<LocalStorage>()),
  );
  sl.registerLazySingleton<DashboardPreferencesDataSource>(
    () => DashboardPreferencesDataSourceImpl(sl<LocalStorage>()),
  );

  // Repositories
  sl.registerLazySingleton<TaskRepository>(
    () => TaskRepositoryImpl(sl<TaskLocalDataSource>()),
  );
  sl.registerLazySingleton<ProjectRepository>(
    () => ProjectRepositoryImpl(sl<ProjectLocalDataSource>()),
  );
  sl.registerLazySingleton<DashboardRepository>(
    () => DashboardRepositoryImpl(sl<DashboardPreferencesDataSource>()),
  );

  // Task UseCases
  sl.registerLazySingleton(() => CreateTask(sl<TaskRepository>()));
  sl.registerLazySingleton(() => UpdateTask(sl<TaskRepository>()));
  sl.registerLazySingleton(() => DeleteTask(sl<TaskRepository>()));
  sl.registerLazySingleton(() => GetTaskById(sl<TaskRepository>()));
  sl.registerLazySingleton(() => GetAllTasks(sl<TaskRepository>()));
  sl.registerLazySingleton(() => SearchTasks(sl<TaskRepository>()));
  sl.registerLazySingleton(() => FilterTasks(sl<TaskRepository>()));
  sl.registerLazySingleton(() => CompleteTask(sl<TaskRepository>()));
  sl.registerLazySingleton(() => RestoreTask(sl<TaskRepository>()));
  sl.registerLazySingleton(() => DuplicateTask(sl<TaskRepository>()));
  sl.registerLazySingleton(() => AddSubtask(sl<TaskRepository>()));
  sl.registerLazySingleton(() => UpdateSubtask(sl<TaskRepository>()));
  sl.registerLazySingleton(() => DeleteSubtask(sl<TaskRepository>()));
  sl.registerLazySingleton(() => GetTasksByDate(sl<TaskRepository>()));

  // Project UseCases
  sl.registerLazySingleton(() => CreateProject(sl<ProjectRepository>()));
  sl.registerLazySingleton(() => UpdateProject(sl<ProjectRepository>()));
  sl.registerLazySingleton(
    () => DeleteProject(sl<ProjectRepository>(), sl<TaskRepository>()),
  );
  sl.registerLazySingleton(
    () => GetAllProjects(sl<ProjectRepository>(), sl<TaskRepository>()),
  );
  sl.registerLazySingleton(
    () => GetProjectDetails(sl<ProjectRepository>(), sl<TaskRepository>()),
  );

  // Dashboard UseCases
  sl.registerLazySingleton(
    () => GetDashboardSummary(
      sl<TaskRepository>(),
      sl<ProjectRepository>(),
      sl<DashboardRepository>(),
    ),
  );
  sl.registerLazySingleton(
    () => GetUpcomingDeadlines(sl<TaskRepository>()),
  );
  sl.registerLazySingleton(
    () => MarkNotificationsRead(sl<DashboardRepository>()),
  );

  // Calendar UseCases
  sl.registerLazySingleton(
    () => GetTasksForCalendarMonth(
      sl<TaskRepository>(),
      sl<ProjectRepository>(),
    ),
  );
  sl.registerLazySingleton(
    () => GetTasksForCalendarDate(sl<TaskRepository>()),
  );

  // BLoCs
  sl.registerFactory(
    () => DashboardBloc(
      getDashboardSummary: sl<GetDashboardSummary>(),
      completeTask: sl<CompleteTask>(),
      restoreTask: sl<RestoreTask>(),
      markNotificationsRead: sl<MarkNotificationsRead>(),
    ),
  );
  sl.registerFactory(
    () => TaskListBloc(
      getAllTasks: sl<GetAllTasks>(),
      filterTasks: sl<FilterTasks>(),
      completeTask: sl<CompleteTask>(),
      restoreTask: sl<RestoreTask>(),
      getAllProjects: sl<GetAllProjects>(),
    ),
  );
  sl.registerFactory(
    () => TaskDetailBloc(
      getTaskById: sl<GetTaskById>(),
      updateTask: sl<UpdateTask>(),
      deleteTask: sl<DeleteTask>(),
      completeTask: sl<CompleteTask>(),
      restoreTask: sl<RestoreTask>(),
      duplicateTask: sl<DuplicateTask>(),
      addSubtask: sl<AddSubtask>(),
      updateSubtask: sl<UpdateSubtask>(),
      deleteSubtask: sl<DeleteSubtask>(),
      getAllProjects: sl<GetAllProjects>(),
    ),
  );
  sl.registerFactory(
    () => CreateTaskBloc(
      createTask: sl<CreateTask>(),
      getAllProjects: sl<GetAllProjects>(),
    ),
  );
  sl.registerFactory(
    () => ProjectBloc(
      getAllProjects: sl<GetAllProjects>(),
      createProject: sl<CreateProject>(),
      updateProject: sl<UpdateProject>(),
      deleteProject: sl<DeleteProject>(),
    ),
  );
  sl.registerFactory(
    () => CalendarBloc(
      getTasksForCalendarMonth: sl<GetTasksForCalendarMonth>(),
    ),
  );
}
