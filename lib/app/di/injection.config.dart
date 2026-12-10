import 'package:get_it/get_it.dart';

import '../../core/storage/local_storage.dart';
import '../../features/backup/data/repositories/backup_repository_impl.dart';
import '../../features/backup/data/services/backup_file_service_impl.dart';
import '../../features/backup/domain/repositories/backup_repository.dart';
import '../../features/backup/domain/services/backup_file_service.dart';
import '../../features/backup/domain/usecases/export_backup_json.dart';
import '../../features/backup/domain/usecases/import_backup_json.dart';
import '../../features/backup/domain/usecases/pick_backup_file.dart';
import '../../features/backup/domain/usecases/save_backup_file.dart';
import '../../features/backup/domain/usecases/validate_backup_json.dart';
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
import '../../features/profile/data/datasources/profile_local_datasource.dart';
import '../../features/profile/data/repositories/profile_repository_impl.dart';
import '../../features/profile/domain/repositories/profile_repository.dart';
import '../../features/profile/domain/usecases/get_user_profile.dart';
import '../../features/profile/domain/usecases/save_app_language.dart';
import '../../features/profile/domain/usecases/save_user_display_name.dart';
import '../../features/profile/domain/usecases/skip_profile_onboarding.dart';
import '../../features/profile/presentation/bloc/profile_bloc.dart';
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
import '../../features/reminders/data/datasources/local_notification_datasource.dart';
import '../../features/reminders/data/repositories/reminder_preferences_repository_impl.dart';
import '../../features/reminders/data/repositories/reminder_repository_impl.dart';
import '../../features/reminders/data/services/notification_id_generator.dart';
import '../../features/reminders/domain/repositories/reminder_preferences_repository.dart';
import '../../features/reminders/domain/repositories/reminder_repository.dart';
import '../../features/reminders/domain/usecases/cancel_task_reminder.dart';
import '../../features/reminders/domain/usecases/get_reminder_permission_status.dart';
import '../../features/reminders/domain/usecases/get_snooze_duration.dart';
import '../../features/reminders/domain/usecases/has_prompted_for_reminder_permissions.dart';
import '../../features/reminders/domain/usecases/open_reminder_settings.dart';
import '../../features/reminders/domain/usecases/reconcile_reminders.dart';
import '../../features/reminders/domain/usecases/request_reminder_permissions.dart';
import '../../features/reminders/domain/usecases/save_snooze_duration.dart';
import '../../features/reminders/domain/usecases/snooze_task_reminder.dart';
import '../../features/reminders/domain/usecases/sync_task_reminder.dart';
import '../../features/reminders/presentation/bloc/reminder_preferences_bloc.dart';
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
import '../../features/tasks/domain/usecases/watch_all_tasks.dart';
import '../../features/tasks/presentation/bloc/create_task/create_task_bloc.dart';
import '../../features/tasks/presentation/bloc/task_detail/task_detail_bloc.dart';
import '../../features/tasks/presentation/bloc/task_list/task_list_bloc.dart';
import '../locale/app_locale_cubit.dart';
import '../services/notification_action_handler.dart';
import '../services/reminder_permission_coordinator.dart';

Future<void> initGetItDependencies(GetIt sl) async {
  // Core (100% offline local storage)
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
  sl.registerLazySingleton<ProfileLocalDataSource>(
    () => ProfileLocalDataSourceImpl(sl<LocalStorage>()),
  );
  sl.registerLazySingleton<NotificationIdGenerator>(
    () => NotificationIdGenerator(sl<LocalStorage>()),
  );
  sl.registerLazySingleton<LocalNotificationDataSource>(
    () => LocalNotificationDataSourceImpl(),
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
  sl.registerLazySingleton<ProfileRepository>(
    () => ProfileRepositoryImpl(sl<ProfileLocalDataSource>()),
  );
  sl.registerLazySingleton<ReminderRepository>(
    () => ReminderRepositoryImpl(
      dataSource: sl<LocalNotificationDataSource>(),
      idGenerator: sl<NotificationIdGenerator>(),
      storage: sl<LocalStorage>(),
      preferencesRepository: sl<ReminderPreferencesRepository>(),
    ),
  );
  sl.registerLazySingleton<ReminderPreferencesRepository>(
    () => ReminderPreferencesRepositoryImpl(sl<LocalStorage>()),
  );
  sl.registerLazySingleton<BackupRepository>(
    () => BackupRepositoryImpl(
      storage: sl<LocalStorage>(),
      reminderRepository: sl<ReminderRepository>(),
      reminderPreferencesRepository: sl<ReminderPreferencesRepository>(),
    ),
  );
  sl.registerLazySingleton<BackupFileService>(() => BackupFileServiceImpl());

  // Reminder UseCases
  sl.registerLazySingleton(() => SyncTaskReminder(sl<ReminderRepository>()));
  sl.registerLazySingleton(() => CancelTaskReminder(sl<ReminderRepository>()));
  sl.registerLazySingleton(
    () => ReconcileReminders(
      sl<TaskRepository>(),
      sl<ProfileRepository>(),
      sl<ReminderRepository>(),
    ),
  );
  sl.registerLazySingleton(
    () => RequestReminderPermissions(sl<ReminderRepository>()),
  );
  sl.registerLazySingleton(
    () => HasPromptedForReminderPermissions(sl<ReminderRepository>()),
  );
  sl.registerLazySingleton(
    () => GetReminderPermissionStatus(sl<ReminderRepository>()),
  );
  sl.registerLazySingleton(
    () => OpenReminderSettings(sl<ReminderRepository>()),
  );
  sl.registerLazySingleton(
    () => GetSnoozeDuration(sl<ReminderPreferencesRepository>()),
  );
  sl.registerLazySingleton(
    () => SaveSnoozeDuration(sl<ReminderPreferencesRepository>()),
  );
  sl.registerLazySingleton(() => SnoozeTaskReminder(sl<ReminderRepository>()));
  sl.registerLazySingleton(
    () => NotificationActionHandler(
      getTaskById: sl<GetTaskById>(),
      completeTask: sl<CompleteTask>(),
      snoozeTaskReminder: sl<SnoozeTaskReminder>(),
      cancelTaskReminder: sl<CancelTaskReminder>(),
    ),
  );
  sl.registerLazySingleton(
    () => ReminderPermissionCoordinator(
      getReminderPermissionStatus: sl<GetReminderPermissionStatus>(),
      hasPromptedForReminderPermissions:
          sl<HasPromptedForReminderPermissions>(),
      requestReminderPermissions: sl<RequestReminderPermissions>(),
    ),
  );

  // Backup UseCases
  sl.registerLazySingleton(() => ExportBackupJson(sl<BackupRepository>()));
  sl.registerLazySingleton(() => ValidateBackupJson(sl<BackupRepository>()));
  sl.registerLazySingleton(() => ImportBackupJson(sl<BackupRepository>()));
  sl.registerLazySingleton(() => PickBackupFile(sl<BackupFileService>()));
  sl.registerLazySingleton(() => SaveBackupFile(sl<BackupFileService>()));

  // Task UseCases
  sl.registerLazySingleton(
    () => CreateTask(
      sl<TaskRepository>(),
      syncTaskReminder: sl<SyncTaskReminder>(),
      profileRepository: sl<ProfileRepository>(),
    ),
  );
  sl.registerLazySingleton(
    () => UpdateTask(
      sl<TaskRepository>(),
      syncTaskReminder: sl<SyncTaskReminder>(),
      profileRepository: sl<ProfileRepository>(),
    ),
  );
  sl.registerLazySingleton(
    () => DeleteTask(
      sl<TaskRepository>(),
      cancelTaskReminder: sl<CancelTaskReminder>(),
    ),
  );
  sl.registerLazySingleton(() => GetTaskById(sl<TaskRepository>()));
  sl.registerLazySingleton(() => GetAllTasks(sl<TaskRepository>()));
  sl.registerLazySingleton(() => WatchAllTasks(sl<TaskRepository>()));
  sl.registerLazySingleton(() => SearchTasks(sl<TaskRepository>()));
  sl.registerLazySingleton(() => FilterTasks(sl<TaskRepository>()));
  sl.registerLazySingleton(
    () => CompleteTask(
      sl<TaskRepository>(),
      cancelTaskReminder: sl<CancelTaskReminder>(),
    ),
  );
  sl.registerLazySingleton(
    () => RestoreTask(
      sl<TaskRepository>(),
      syncTaskReminder: sl<SyncTaskReminder>(),
      profileRepository: sl<ProfileRepository>(),
    ),
  );
  sl.registerLazySingleton(
    () => DuplicateTask(
      sl<TaskRepository>(),
      syncTaskReminder: sl<SyncTaskReminder>(),
      profileRepository: sl<ProfileRepository>(),
    ),
  );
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

  // Profile UseCases
  sl.registerLazySingleton(() => GetUserProfile(sl<ProfileRepository>()));
  sl.registerLazySingleton(() => SaveUserDisplayName(sl<ProfileRepository>()));
  sl.registerLazySingleton(
    () => SkipProfileOnboarding(sl<ProfileRepository>()),
  );
  sl.registerLazySingleton(() => SaveAppLanguage(sl<ProfileRepository>()));

  // Dashboard UseCases
  sl.registerLazySingleton(
    () => GetDashboardSummary(
      sl<TaskRepository>(),
      sl<ProjectRepository>(),
      sl<DashboardRepository>(),
      sl<ProfileRepository>(),
    ),
  );
  sl.registerLazySingleton(() => GetUpcomingDeadlines(sl<TaskRepository>()));
  sl.registerLazySingleton(
    () => MarkNotificationsRead(sl<DashboardRepository>()),
  );

  // Calendar UseCases
  sl.registerLazySingleton(
    () =>
        GetTasksForCalendarMonth(sl<TaskRepository>(), sl<ProjectRepository>()),
  );
  sl.registerLazySingleton(() => GetTasksForCalendarDate(sl<TaskRepository>()));

  // BLoCs & Cubits
  sl.registerFactoryParam<AppLocaleCubit, String?, void>(
    (initialLanguageCode, _) => AppLocaleCubit(
      getUserProfile: sl<GetUserProfile>(),
      saveAppLanguage: sl<SaveAppLanguage>(),
      initialLanguageCode: initialLanguageCode,
    ),
  );
  sl.registerFactory(
    () => DashboardBloc(
      getDashboardSummary: sl<GetDashboardSummary>(),
      completeTask: sl<CompleteTask>(),
      restoreTask: sl<RestoreTask>(),
      markNotificationsRead: sl<MarkNotificationsRead>(),
      watchAllTasks: sl<WatchAllTasks>(),
    ),
  );
  sl.registerFactory(
    () => TaskListBloc(
      getAllTasks: sl<GetAllTasks>(),
      filterTasks: sl<FilterTasks>(),
      completeTask: sl<CompleteTask>(),
      restoreTask: sl<RestoreTask>(),
      getAllProjects: sl<GetAllProjects>(),
      watchAllTasks: sl<WatchAllTasks>(),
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
      reminderPermissionCoordinator: sl<ReminderPermissionCoordinator>(),
    ),
  );
  sl.registerFactory(
    () => CreateTaskBloc(
      createTask: sl<CreateTask>(),
      getAllProjects: sl<GetAllProjects>(),
      reminderPermissionCoordinator: sl<ReminderPermissionCoordinator>(),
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
    () =>
        CalendarBloc(getTasksForCalendarMonth: sl<GetTasksForCalendarMonth>()),
  );
  sl.registerFactory(
    () => ProfileBloc(
      getUserProfile: sl<GetUserProfile>(),
      saveUserDisplayName: sl<SaveUserDisplayName>(),
      skipProfileOnboarding: sl<SkipProfileOnboarding>(),
    ),
  );
  sl.registerFactory(
    () => ReminderPreferencesBloc(
      getSnoozeDuration: sl<GetSnoozeDuration>(),
      saveSnoozeDuration: sl<SaveSnoozeDuration>(),
    ),
  );
}
