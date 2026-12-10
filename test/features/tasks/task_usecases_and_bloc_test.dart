import 'package:bloc_test/bloc_test.dart';
import 'package:daymark/app/services/reminder_permission_coordinator.dart';
import 'package:daymark/core/error/failures.dart';
import 'package:daymark/core/result/result.dart';
import 'package:daymark/core/usecase/usecase.dart';
import 'package:daymark/features/profile/domain/entities/user_profile.dart';
import 'package:daymark/features/profile/domain/repositories/profile_repository.dart';
import 'package:daymark/features/projects/domain/entities/project.dart';
import 'package:daymark/features/projects/domain/entities/project_with_stats.dart';
import 'package:daymark/features/projects/domain/enums/project_category.dart';
import 'package:daymark/features/projects/domain/usecases/get_all_projects.dart';
import 'package:daymark/features/reminders/domain/entities/reminder_permission_status.dart';
import 'package:daymark/features/reminders/domain/entities/reminder_schedule_result.dart';
import 'package:daymark/features/reminders/domain/repositories/reminder_repository.dart';
import 'package:daymark/features/reminders/domain/usecases/cancel_task_reminder.dart';
import 'package:daymark/features/reminders/domain/usecases/get_reminder_permission_status.dart';
import 'package:daymark/features/reminders/domain/usecases/has_prompted_for_reminder_permissions.dart';
import 'package:daymark/features/reminders/domain/usecases/request_reminder_permissions.dart';
import 'package:daymark/features/reminders/domain/usecases/sync_task_reminder.dart';
import 'package:daymark/features/tasks/domain/entities/subtask.dart';
import 'package:daymark/features/tasks/domain/entities/task.dart';
import 'package:daymark/features/tasks/domain/enums/task_priority.dart';
import 'package:daymark/features/tasks/domain/enums/task_status.dart';
import 'package:daymark/features/tasks/domain/repositories/task_repository.dart';
import 'package:daymark/features/tasks/domain/usecases/add_subtask.dart';
import 'package:daymark/features/tasks/domain/usecases/complete_task.dart';
import 'package:daymark/features/tasks/domain/usecases/create_task.dart';
import 'package:daymark/features/tasks/domain/usecases/delete_subtask.dart';
import 'package:daymark/features/tasks/domain/usecases/delete_task.dart';
import 'package:daymark/features/tasks/domain/usecases/duplicate_task.dart';
import 'package:daymark/features/tasks/domain/usecases/get_task_by_id.dart';
import 'package:daymark/features/tasks/domain/usecases/restore_task.dart';
import 'package:daymark/features/tasks/domain/usecases/update_subtask.dart';
import 'package:daymark/features/tasks/domain/usecases/update_task.dart';
import 'package:daymark/features/tasks/presentation/bloc/create_task/create_task_bloc.dart';
import 'package:daymark/features/tasks/presentation/bloc/create_task/create_task_event.dart';
import 'package:daymark/features/tasks/presentation/bloc/create_task/create_task_state.dart';
import 'package:daymark/features/tasks/presentation/bloc/task_detail/task_detail_bloc.dart';
import 'package:daymark/features/tasks/presentation/bloc/task_detail/task_detail_event.dart';
import 'package:daymark/features/tasks/presentation/bloc/task_detail/task_detail_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockTaskRepository extends Mock implements TaskRepository {}

class _MockReminderRepository extends Mock implements ReminderRepository {}

class _MockProfileRepository extends Mock implements ProfileRepository {}

class _MockGetAllProjects extends Mock implements GetAllProjects {}

void main() {
  late _MockTaskRepository taskRepo;
  late _MockReminderRepository reminderRepo;
  late _MockProfileRepository profileRepo;
  late _MockGetAllProjects getAllProjects;

  final futureDate = DateTime.now().add(const Duration(days: 2));

  TaskEntity makeTask({
    String id = 't_1',
    TaskStatus status = TaskStatus.active,
    bool reminderEnabled = true,
  }) {
    return TaskEntity(
      id: id,
      title: 'Test Task',
      description: 'Notes',
      projectId: null,
      priority: TaskPriority.high,
      status: status,
      dueDate: futureDate,
      dueTime: '14:00',
      reminderEnabled: reminderEnabled,
      reminderOffsetMinutes: 30,
      createdAt: DateTime(2026, 12, 10),
      updatedAt: DateTime(2026, 12, 10),
      subtasks: const [
        SubtaskEntity(id: 's_1', title: 'Step 1', isDone: false),
      ],
    );
  }

  setUpAll(() {
    registerFallbackValue(makeTask());
    registerFallbackValue(const NoParams());
  });

  setUp(() {
    taskRepo = _MockTaskRepository();
    reminderRepo = _MockReminderRepository();
    profileRepo = _MockProfileRepository();
    getAllProjects = _MockGetAllProjects();

    when(() => profileRepo.getProfile()).thenAnswer(
      (_) async => const Success(
        UserProfile(
          displayName: 'Aria',
          hasCompletedOnboarding: true,
          languageCode: 'en',
        ),
      ),
    );
    when(() => taskRepo.createTask(any())).thenAnswer(
      (inv) async => Success(inv.positionalArguments[0] as TaskEntity),
    );
    when(() => taskRepo.updateTask(any())).thenAnswer(
      (inv) async => Success(inv.positionalArguments[0] as TaskEntity),
    );
    when(() => taskRepo.deleteTask(any()))
        .thenAnswer((_) async => const Success(null));
    when(
      () => reminderRepo.syncTaskReminder(
        any(),
        localeCode: any(named: 'localeCode'),
      ),
    ).thenAnswer(
      (_) async => const Success(
        ReminderScheduleOutcome(
          taskId: 't_1',
          status: ReminderScheduleStatus.permissionDenied,
        ),
      ),
    );
    when(() => reminderRepo.cancelTaskReminder(any()))
        .thenAnswer((_) async => const Success(null));
  });

  group('Task UseCases reminder coordination', () {
    test(
      'CreateTask persists task even when reminder permission is denied',
      () async {
        final useCase = CreateTask(
          taskRepo,
          syncTaskReminder: SyncTaskReminder(reminderRepo),
          profileRepository: profileRepo,
        );

        final result = await useCase(
          CreateTaskParams(
            title: 'Write tests',
            dueDate: futureDate,
            dueTime: '14:00',
            reminderEnabled: true,
            reminderOffsetMinutes: 15,
          ),
        );

        expect(result.isSuccess, isTrue);
        verify(() => taskRepo.createTask(any())).called(1);
        verify(() => reminderRepo.syncTaskReminder(any(), localeCode: 'en'))
            .called(1);
      },
    );

    test(
      'CompleteTask cancels reminder and RestoreTask resyncs reminder',
      () async {
        final activeTask = makeTask(status: TaskStatus.active);
        final completedTask = makeTask(status: TaskStatus.completed);

        when(() => taskRepo.getTaskById('t_1'))
            .thenAnswer((_) async => Success(activeTask));
        final complete = CompleteTask(
          taskRepo,
          cancelTaskReminder: CancelTaskReminder(reminderRepo),
        );
        final completeRes = await complete(
          const CompleteTaskParams(taskId: 't_1'),
        );
        expect(completeRes.isSuccess, isTrue);
        verify(() => reminderRepo.cancelTaskReminder('t_1')).called(1);

        when(() => taskRepo.getTaskById('t_1'))
            .thenAnswer((_) async => Success(completedTask));
        final restore = RestoreTask(
          taskRepo,
          syncTaskReminder: SyncTaskReminder(reminderRepo),
          profileRepository: profileRepo,
        );
        final restoreRes = await restore(
          const RestoreTaskParams(taskId: 't_1'),
        );
        expect(restoreRes.isSuccess, isTrue);
        verify(() => reminderRepo.syncTaskReminder(any(), localeCode: 'en'))
            .called(1);
      },
    );

    test('DeleteTask deletes record and cancels reminder', () async {
      final delete = DeleteTask(
        taskRepo,
        cancelTaskReminder: CancelTaskReminder(reminderRepo),
      );
      final res = await delete(const DeleteTaskParams(taskId: 't_1'));
      expect(res.isSuccess, isTrue);
      verify(() => taskRepo.deleteTask('t_1')).called(1);
      verify(() => reminderRepo.cancelTaskReminder('t_1')).called(1);
    });

    test(
      'surfaces reminder failures without rejecting persisted task changes',
      () async {
        when(
          () => reminderRepo.syncTaskReminder(
            any(),
            localeCode: any(named: 'localeCode'),
          ),
        ).thenAnswer(
          (_) async => const ResultFailure(ReminderFailure('Schedule failed')),
        );
        final useCase = CreateTask(
          taskRepo,
          syncTaskReminder: SyncTaskReminder(reminderRepo),
          profileRepository: profileRepo,
        );

        final result = await useCase(
          CreateTaskParams(
            title: 'Write tests',
            dueDate: futureDate,
            dueTime: '14:00',
            reminderEnabled: true,
            reminderOffsetMinutes: 15,
          ),
        );

        expect(result.isSuccess, isTrue);
        expect(result.valueOrNull?.task, isNotNull);
        expect(result.valueOrNull?.reminderFailure?.message, 'Schedule failed');
      },
    );

    test('surfaces cancellation failure after deleting a task', () async {
      when(() => reminderRepo.cancelTaskReminder(any())).thenAnswer(
        (_) async =>
            const ResultFailure(ReminderFailure('Cancellation failed')),
      );
      final delete = DeleteTask(
        taskRepo,
        cancelTaskReminder: CancelTaskReminder(reminderRepo),
      );

      final result = await delete(const DeleteTaskParams(taskId: 't_1'));

      expect(result.isSuccess, isTrue);
      expect(
        result.valueOrNull?.reminderFailure?.message,
        'Cancellation failed',
      );
    });
  });

  group('CreateTaskBloc', () {
    blocTest<CreateTaskBloc, CreateTaskState>(
      'requests permission contextually on submit with reminderEnabled=true and surfaces permissionDenied status',
      build: () {
        when(() => reminderRepo.getPermissionStatus()).thenAnswer(
          (_) async => const Success(
            ReminderPermissionInfo(
              state: ReminderPermissionState.denied,
              exactAlarmsGranted: false,
            ),
          ),
        );
        when(() => reminderRepo.hasPromptedForPermission())
            .thenAnswer((_) async => const Success(false));
        when(() => reminderRepo.requestPermissions()).thenAnswer(
          (_) async => const Success(
            ReminderPermissionInfo(
              state: ReminderPermissionState.permanentlyDenied,
              exactAlarmsGranted: false,
            ),
          ),
        );
        return CreateTaskBloc(
          createTask: CreateTask(
            taskRepo,
            syncTaskReminder: SyncTaskReminder(reminderRepo),
            profileRepository: profileRepo,
          ),
          getAllProjects: getAllProjects,
          reminderPermissionCoordinator: ReminderPermissionCoordinator(
            getReminderPermissionStatus: GetReminderPermissionStatus(
              reminderRepo,
            ),
            hasPromptedForReminderPermissions:
                HasPromptedForReminderPermissions(reminderRepo),
            requestReminderPermissions: RequestReminderPermissions(
              reminderRepo,
            ),
          ),
        );
      },
      act: (bloc) => bloc.add(
        CreateTaskSubmitted(
          title: 'Doctor Visit',
          description: '',
          projectId: null,
          priority: TaskPriority.high,
          dueDate: futureDate,
          dueTime: '14:00',
          reminderEnabled: true,
          reminderOffsetMinutes: 30,
        ),
      ),
      verify: (bloc) {
        expect(bloc.state.status, CreateTaskStatus.success);
        expect(
          bloc.state.reminderScheduleStatus,
          ReminderScheduleStatus.permissionDenied,
        );
        verify(() => reminderRepo.requestPermissions()).called(1);
      },
    );
  });

  group('TaskDetailBloc', () {
    blocTest<TaskDetailBloc, TaskDetailState>(
      'emits typed TaskDetailStatusCode.subtaskAdded without hardcoded English string',
      build: () {
        final task = makeTask();
        when(() => taskRepo.getTaskById('t_1'))
            .thenAnswer((_) async => Success(task));
        when(() => getAllProjects(any())).thenAnswer(
          (_) async => Success(
            ProjectsOverviewData(
              projects: [
                ProjectWithStats(
                  project: ProjectEntity(
                    id: 'p_1',
                    name: 'Work',
                    category: ProjectCategory.product,
                    dueDate: null,
                    createdAt: DateTime(2026, 12, 10),
                  ),
                  tasks: [task],
                  totalTasks: 1,
                  completedTasks: 0,
                  progressPercent: 0,
                ),
              ],
              totalTasks: 1,
              completedTasks: 0,
              overallProgressPercent: 0,
            ),
          ),
        );
        return TaskDetailBloc(
          getTaskById: GetTaskById(taskRepo),
          updateTask: UpdateTask(
            taskRepo,
            syncTaskReminder: SyncTaskReminder(reminderRepo),
            profileRepository: profileRepo,
          ),
          deleteTask: DeleteTask(
            taskRepo,
            cancelTaskReminder: CancelTaskReminder(reminderRepo),
          ),
          completeTask: CompleteTask(
            taskRepo,
            cancelTaskReminder: CancelTaskReminder(reminderRepo),
          ),
          restoreTask: RestoreTask(
            taskRepo,
            syncTaskReminder: SyncTaskReminder(reminderRepo),
            profileRepository: profileRepo,
          ),
          duplicateTask: DuplicateTask(
            taskRepo,
            syncTaskReminder: SyncTaskReminder(reminderRepo),
            profileRepository: profileRepo,
          ),
          addSubtask: AddSubtask(taskRepo),
          updateSubtask: UpdateSubtask(taskRepo),
          deleteSubtask: DeleteSubtask(taskRepo),
          getAllProjects: getAllProjects,
          reminderPermissionCoordinator: ReminderPermissionCoordinator(
            getReminderPermissionStatus: GetReminderPermissionStatus(
              reminderRepo,
            ),
            hasPromptedForReminderPermissions:
                HasPromptedForReminderPermissions(reminderRepo),
            requestReminderPermissions: RequestReminderPermissions(
              reminderRepo,
            ),
          ),
        );
      },
      act: (bloc) async {
        bloc.add(const TaskDetailLoadedEvent('t_1'));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const TaskDetailSubtaskAdded('Step 2'));
      },
      verify: (bloc) {
        expect(bloc.state, isA<TaskDetailLoaded>());
        final loaded = bloc.state as TaskDetailLoaded;
        expect(loaded.statusCode, TaskDetailStatusCode.subtaskAdded);
        expect(loaded.statusMessage, isNull);
        expect(loaded.task.subtasks.length, 2);
      },
    );
  });
}
