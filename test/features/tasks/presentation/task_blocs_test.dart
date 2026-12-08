import 'package:bloc_test/bloc_test.dart';
import 'package:daymark/core/error/failures.dart';
import 'package:daymark/core/result/result.dart';
import 'package:daymark/core/usecase/usecase.dart';
import 'package:daymark/features/projects/domain/entities/project.dart';
import 'package:daymark/features/projects/domain/entities/project_with_stats.dart';
import 'package:daymark/features/projects/domain/enums/project_category.dart';
import 'package:daymark/features/projects/domain/usecases/get_all_projects.dart';
import 'package:daymark/features/tasks/domain/entities/task.dart';
import 'package:daymark/features/tasks/domain/enums/task_filter.dart';
import 'package:daymark/features/tasks/domain/enums/task_priority.dart';
import 'package:daymark/features/tasks/domain/enums/task_status.dart';
import 'package:daymark/features/tasks/domain/usecases/add_subtask.dart';
import 'package:daymark/features/tasks/domain/usecases/complete_task.dart';
import 'package:daymark/features/tasks/domain/usecases/create_task.dart';
import 'package:daymark/features/tasks/domain/usecases/delete_subtask.dart';
import 'package:daymark/features/tasks/domain/usecases/delete_task.dart';
import 'package:daymark/features/tasks/domain/usecases/duplicate_task.dart';
import 'package:daymark/features/tasks/domain/usecases/filter_tasks.dart';
import 'package:daymark/features/tasks/domain/usecases/get_all_tasks.dart';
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
import 'package:daymark/features/tasks/presentation/bloc/task_list/task_list_bloc.dart';
import 'package:daymark/features/tasks/presentation/bloc/task_list/task_list_event.dart';
import 'package:daymark/features/tasks/presentation/bloc/task_list/task_list_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockGetAllTasks extends Mock implements GetAllTasks {}

class MockFilterTasks extends Mock implements FilterTasks {}

class MockCompleteTask extends Mock implements CompleteTask {}

class MockRestoreTask extends Mock implements RestoreTask {}

class MockGetAllProjects extends Mock implements GetAllProjects {}

class MockGetTaskById extends Mock implements GetTaskById {}

class MockUpdateTask extends Mock implements UpdateTask {}

class MockDeleteTask extends Mock implements DeleteTask {}

class MockDuplicateTask extends Mock implements DuplicateTask {}

class MockAddSubtask extends Mock implements AddSubtask {}

class MockUpdateSubtask extends Mock implements UpdateSubtask {}

class MockDeleteSubtask extends Mock implements DeleteSubtask {}

class MockCreateTask extends Mock implements CreateTask {}

void main() {
  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const FilterTasksParams());
    registerFallbackValue(const CompleteTaskParams(taskId: 't1'));
    registerFallbackValue(const RestoreTaskParams(taskId: 't1'));
    registerFallbackValue(const GetTaskByIdParams(taskId: 't1'));
    registerFallbackValue(
      CreateTaskParams(
        title: 't',
        dueDate: DateTime(2026, 12, 5),
        dueTime: '10:00 AM',
      ),
    );
  });

  final sampleTask = TaskEntity(
    id: 't1',
    title: 'Finalize Q4 Roadmap Deck',
    description: 'Board appendix',
    projectId: 'p1',
    priority: TaskPriority.high,
    status: TaskStatus.active,
    dueDate: DateTime(2026, 12, 5),
    dueTime: '4:00 PM',
    reminderEnabled: true,
    reminderOffsetMinutes: 30,
    createdAt: DateTime(2026, 12, 1),
    updatedAt: DateTime(2026, 12, 5),
    subtasks: const [],
  );

  final sampleProjectsOverview = ProjectsOverviewData(
    projects: [
      ProjectWithStats(
        project: ProjectEntity(
          id: 'p1',
          name: 'Product Strategy',
          category: ProjectCategory.product,
          dueDate: DateTime(2026, 12, 12),
          createdAt: DateTime(2026, 12, 1),
        ),
        tasks: [sampleTask],
        totalTasks: 1,
        completedTasks: 0,
        progressPercent: 0,
      ),
    ],
    totalTasks: 1,
    completedTasks: 0,
    overallProgressPercent: 0,
  );

  group('TaskListBloc', () {
    late MockGetAllTasks getAllTasks;
    late MockFilterTasks filterTasks;
    late MockCompleteTask completeTask;
    late MockRestoreTask restoreTask;
    late MockGetAllProjects getAllProjects;

    setUp(() {
      getAllTasks = MockGetAllTasks();
      filterTasks = MockFilterTasks();
      completeTask = MockCompleteTask();
      restoreTask = MockRestoreTask();
      getAllProjects = MockGetAllProjects();
    });

    blocTest<TaskListBloc, TaskListState>(
      'emits [TaskListLoading, TaskListLoaded] on TaskListLoadedEvent',
      build: () {
        when(() => getAllTasks(any())).thenAnswer(
          (_) async => Success([sampleTask]),
        );
        when(() => getAllProjects(any())).thenAnswer(
          (_) async => Success(sampleProjectsOverview),
        );
        when(() => filterTasks(any())).thenAnswer(
          (_) async => Success([sampleTask]),
        );
        return TaskListBloc(
          getAllTasks: getAllTasks,
          filterTasks: filterTasks,
          completeTask: completeTask,
          restoreTask: restoreTask,
          getAllProjects: getAllProjects,
        );
      },
      act: (bloc) => bloc.add(const TaskListLoadedEvent()),
      expect: () => [
        const TaskListLoading(),
        isA<TaskListLoaded>()
            .having((s) => s.tasks.length, 'tasks.length', 1)
            .having((s) => s.filter, 'filter', TaskFilter.all),
      ],
    );

    blocTest<TaskListBloc, TaskListState>(
      'emits [TaskListLoading, TaskListError] when GetAllTasks fails',
      build: () {
        when(() => getAllTasks(any())).thenAnswer(
          (_) async => const ResultFailure(StorageUnavailableFailure()),
        );
        return TaskListBloc(
          getAllTasks: getAllTasks,
          filterTasks: filterTasks,
          completeTask: completeTask,
          restoreTask: restoreTask,
          getAllProjects: getAllProjects,
        );
      },
      act: (bloc) => bloc.add(const TaskListLoadedEvent()),
      expect: () => [
        const TaskListLoading(),
        isA<TaskListError>(),
      ],
    );
  });

  group('TaskDetailBloc', () {
    late MockGetTaskById getTaskById;
    late MockUpdateTask updateTask;
    late MockDeleteTask deleteTask;
    late MockCompleteTask completeTask;
    late MockRestoreTask restoreTask;
    late MockDuplicateTask duplicateTask;
    late MockAddSubtask addSubtask;
    late MockUpdateSubtask updateSubtask;
    late MockDeleteSubtask deleteSubtask;
    late MockGetAllProjects getAllProjects;

    setUp(() {
      getTaskById = MockGetTaskById();
      updateTask = MockUpdateTask();
      deleteTask = MockDeleteTask();
      completeTask = MockCompleteTask();
      restoreTask = MockRestoreTask();
      duplicateTask = MockDuplicateTask();
      addSubtask = MockAddSubtask();
      updateSubtask = MockUpdateSubtask();
      deleteSubtask = MockDeleteSubtask();
      getAllProjects = MockGetAllProjects();
    });

    blocTest<TaskDetailBloc, TaskDetailState>(
      'emits [TaskDetailLoading, TaskDetailNotFound] for invalid task ID',
      build: () {
        when(() => getTaskById(any())).thenAnswer(
          (_) async => const ResultFailure(TaskNotFoundFailure()),
        );
        when(() => getAllProjects(any())).thenAnswer(
          (_) async => Success(sampleProjectsOverview),
        );
        return TaskDetailBloc(
          getTaskById: getTaskById,
          updateTask: updateTask,
          deleteTask: deleteTask,
          completeTask: completeTask,
          restoreTask: restoreTask,
          duplicateTask: duplicateTask,
          addSubtask: addSubtask,
          updateSubtask: updateSubtask,
          deleteSubtask: deleteSubtask,
          getAllProjects: getAllProjects,
        );
      },
      act: (bloc) => bloc.add(const TaskDetailLoadedEvent('missing_id')),
      expect: () => [
        const TaskDetailLoading(),
        isA<TaskDetailNotFound>(),
      ],
    );
  });

  group('CreateTaskBloc', () {
    late MockCreateTask createTask;
    late MockGetAllProjects getAllProjects;

    setUp(() {
      createTask = MockCreateTask();
      getAllProjects = MockGetAllProjects();
    });

    blocTest<CreateTaskBloc, CreateTaskState>(
      'emits validationError when CreateTask returns ValidationFailure',
      build: () {
        when(() => createTask(any())).thenAnswer(
          (_) async => const ResultFailure(
            ValidationFailure('Please enter a task title before creating.'),
          ),
        );
        return CreateTaskBloc(
          createTask: createTask,
          getAllProjects: getAllProjects,
        );
      },
      act: (bloc) => bloc.add(
        CreateTaskSubmitted(
          title: '',
          description: '',
          projectId: null,
          priority: TaskPriority.high,
          dueDate: DateTime(2026, 12, 6),
          dueTime: '10:30 AM',
          reminderEnabled: true,
          reminderOffsetMinutes: 30,
        ),
      ),
      expect: () => [
        isA<CreateTaskState>().having(
          (s) => s.status,
          'status',
          CreateTaskStatus.submitting,
        ),
        isA<CreateTaskState>()
            .having((s) => s.status, 'status', CreateTaskStatus.ready)
            .having(
              (s) => s.validationError,
              'validationError',
              'Please enter a task title before creating.',
            ),
      ],
    );
  });
}
