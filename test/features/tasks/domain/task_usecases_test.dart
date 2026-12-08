import 'package:daymark/core/error/failures.dart';
import 'package:daymark/core/result/result.dart';
import 'package:daymark/core/utils/date_time_utils.dart';
import 'package:daymark/features/tasks/domain/entities/subtask.dart';
import 'package:daymark/features/tasks/domain/entities/task.dart';
import 'package:daymark/features/tasks/domain/enums/task_filter.dart';
import 'package:daymark/features/tasks/domain/enums/task_priority.dart';
import 'package:daymark/features/tasks/domain/enums/task_sort.dart';
import 'package:daymark/features/tasks/domain/enums/task_status.dart';
import 'package:daymark/features/tasks/domain/repositories/task_repository.dart';
import 'package:daymark/features/tasks/domain/usecases/add_subtask.dart';
import 'package:daymark/features/tasks/domain/usecases/complete_task.dart';
import 'package:daymark/features/tasks/domain/usecases/create_task.dart';
import 'package:daymark/features/tasks/domain/usecases/delete_subtask.dart';
import 'package:daymark/features/tasks/domain/usecases/duplicate_task.dart';
import 'package:daymark/features/tasks/domain/usecases/filter_tasks.dart';
import 'package:daymark/features/tasks/domain/usecases/get_tasks_by_date.dart';
import 'package:daymark/features/tasks/domain/usecases/restore_task.dart';
import 'package:daymark/features/tasks/domain/usecases/update_subtask.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeTaskRepository implements TaskRepository {
  final List<TaskEntity> store = [];

  @override
  Future<Result<TaskEntity>> createTask(TaskEntity task) async {
    store.add(task);
    return Success(task);
  }

  @override
  Future<Result<void>> deleteTask(String id) async {
    final before = store.length;
    store.removeWhere((t) => t.id == id);
    if (store.length == before) {
      return const ResultFailure(TaskNotFoundFailure());
    }
    return const Success(null);
  }

  @override
  Future<Result<List<TaskEntity>>> getAllTasks() async => Success([...store]);

  @override
  Future<Result<TaskEntity>> getTaskById(String id) async {
    for (final t in store) {
      if (t.id == id) return Success(t);
    }
    return const ResultFailure(TaskNotFoundFailure());
  }

  @override
  Future<Result<List<TaskEntity>>> getTasksByDate(DateTime date) async {
    return Success(
      store.where((t) => DateTimeUtils.isSameDay(t.dueDate, date)).toList(),
    );
  }

  @override
  Future<Result<void>> moveProjectTasksToUnassigned(String projectId) async {
    for (var i = 0; i < store.length; i++) {
      if (store[i].projectId == projectId) {
        store[i] = store[i].copyWith(clearProjectId: true);
      }
    }
    return const Success(null);
  }

  @override
  Future<Result<TaskEntity>> updateTask(TaskEntity task) async {
    final index = store.indexWhere((t) => t.id == task.id);
    if (index == -1) return const ResultFailure(TaskNotFoundFailure());
    store[index] = task;
    return Success(task);
  }
}

void main() {
  late FakeTaskRepository repo;

  setUp(() {
    repo = FakeTaskRepository();
  });

  group('CreateTask UseCase', () {
    test(
      'returns ValidationFailure when title is empty or whitespace',
      () async {
        final useCase = CreateTask(repo);
        final result = await useCase(
          CreateTaskParams(
            title: '   ',
            dueDate: DateTime(2026, 12, 5),
            dueTime: '10:30 AM',
          ),
        );
        expect(result.isFailure, isTrue);
        expect(result.failureOrNull, isA<ValidationFailure>());
        expect(repo.store, isEmpty);
      },
    );

    test(
      'creates task with normalized unassigned projectId and active status',
      () async {
        final useCase = CreateTask(repo);
        final result = await useCase(
          CreateTaskParams(
            title: 'Prepare Q1 hiring plan',
            projectId: 'unassigned',
            priority: TaskPriority.high,
            dueDate: DateTime(2026, 12, 6),
            dueTime: '10:30 AM',
          ),
        );
        expect(result.isSuccess, isTrue);
        final created = result.valueOrNull!;
        expect(created.title, 'Prepare Q1 hiring plan');
        expect(created.projectId, isNull);
        expect(created.status, TaskStatus.active);
        expect(repo.store.length, 1);
      },
    );
  });

  group('CompleteTask, RestoreTask & DuplicateTask', () {
    late TaskEntity sample;

    setUp(() {
      sample = TaskEntity(
        id: 't1',
        title: 'Review API Auth Spec',
        description: 'Details',
        projectId: 'p1',
        priority: TaskPriority.medium,
        status: TaskStatus.active,
        dueDate: DateTime(2026, 12, 5),
        dueTime: '2:30 PM',
        reminderEnabled: true,
        reminderOffsetMinutes: 15,
        createdAt: DateTime(2026, 12, 1),
        updatedAt: DateTime(2026, 12, 5),
        subtasks: const [
          SubtaskEntity(id: 's1', title: 'Check policy', isDone: true),
        ],
      );
      repo.store.add(sample);
    });

    test(
      'CompleteTask marks task completed and RestoreTask restores to active',
      () async {
        final complete = CompleteTask(repo);
        final restore = RestoreTask(repo);

        final doneResult = await complete(
          const CompleteTaskParams(taskId: 't1'),
        );
        expect(doneResult.isSuccess, isTrue);
        expect(doneResult.valueOrNull!.status, TaskStatus.completed);

        final restoredResult = await restore(
          const RestoreTaskParams(taskId: 't1'),
        );
        expect(restoredResult.isSuccess, isTrue);
        expect(restoredResult.valueOrNull!.status, TaskStatus.active);
      },
    );

    test('DuplicateTask creates active copy with new IDs', () async {
      final duplicate = DuplicateTask(repo);
      final result = await duplicate(const DuplicateTaskParams(taskId: 't1'));
      expect(result.isSuccess, isTrue);
      final copy = result.valueOrNull!;
      expect(copy.id, isNot('t1'));
      expect(copy.title, 'Review API Auth Spec (Copy)');
      expect(copy.status, TaskStatus.active);
      expect(copy.subtasks.first.id, isNot('s1'));
      expect(repo.store.length, 2);
    });
  });

  group('FilterTasks & GetTasksByDate', () {
    setUp(() {
      repo.store.addAll([
        TaskEntity(
          id: 't1',
          title: 'High Today',
          description: '',
          projectId: 'p1',
          priority: TaskPriority.high,
          status: TaskStatus.active,
          dueDate: DateTime(2026, 12, 5),
          dueTime: '4:00 PM',
          reminderEnabled: false,
          reminderOffsetMinutes: 30,
          createdAt: DateTime(2026, 12, 1),
          updatedAt: DateTime(2026, 12, 5),
          subtasks: const [],
        ),
        TaskEntity(
          id: 't2',
          title: 'Completed Past',
          description: '',
          projectId: 'p2',
          priority: TaskPriority.low,
          status: TaskStatus.completed,
          dueDate: DateTime(2026, 12, 4),
          dueTime: '9:00 AM',
          reminderEnabled: false,
          reminderOffsetMinutes: 30,
          createdAt: DateTime(2026, 12, 1),
          updatedAt: DateTime(2026, 12, 4),
          subtasks: const [],
        ),
        TaskEntity(
          id: 't3',
          title: 'Medium Future',
          description: '',
          projectId: 'p1',
          priority: TaskPriority.medium,
          status: TaskStatus.active,
          dueDate: DateTime(2026, 12, 7),
          dueTime: '10:00 AM',
          reminderEnabled: false,
          reminderOffsetMinutes: 30,
          createdAt: DateTime(2026, 12, 1),
          updatedAt: DateTime(2026, 12, 5),
          subtasks: const [],
        ),
      ]);
    });

    test('filters upcoming tasks and sorts by priority', () async {
      final filterTasks = FilterTasks(repo);
      final result = await filterTasks(
        FilterTasksParams(
          filter: TaskFilter.upcoming,
          sort: TaskSort.priority,
          referenceToday: DateTime(2026, 12, 5),
        ),
      );
      expect(result.isSuccess, isTrue);
      final list = result.valueOrNull!;
      expect(list.map((t) => t.id), ['t1', 't3']);
    });

    test('filters by search query matching project name', () async {
      final filterTasks = FilterTasks(repo);
      final result = await filterTasks(
        FilterTasksParams(
          query: 'Strategy',
          projectNamesById: const {'p1': 'Product Strategy', 'p2': 'Client'},
          referenceToday: DateTime(2026, 12, 5),
        ),
      );
      expect(result.isSuccess, isTrue);
      expect(result.valueOrNull!.length, 2);
    });

    test('GetTasksByDate returns tasks for selected date only', () async {
      final getByDate = GetTasksByDate(repo);
      final result = await getByDate(
        GetTasksByDateParams(date: DateTime(2026, 12, 5)),
      );
      expect(result.isSuccess, isTrue);
      expect(result.valueOrNull!.map((t) => t.id), ['t1']);
    });
  });

  group('Subtask UseCases', () {
    test(
      'Add, Update, and Delete subtask modify task subtasks cleanly',
      () async {
        repo.store.add(
          TaskEntity(
            id: 't1',
            title: 'Parent',
            description: '',
            projectId: null,
            priority: TaskPriority.low,
            status: TaskStatus.active,
            dueDate: DateTime(2026, 12, 5),
            dueTime: '9:00 AM',
            reminderEnabled: false,
            reminderOffsetMinutes: 30,
            createdAt: DateTime(2026, 12, 1),
            updatedAt: DateTime(2026, 12, 5),
            subtasks: const [],
          ),
        );

        final add = AddSubtask(repo);
        final update = UpdateSubtask(repo);
        final delete = DeleteSubtask(repo);

        final added = await add(
          const AddSubtaskParams(taskId: 't1', title: 'Step 1'),
        );
        expect(added.valueOrNull!.subtasks.length, 1);
        final subId = added.valueOrNull!.subtasks.first.id;

        final updated = await update(
          UpdateSubtaskParams(taskId: 't1', subtaskId: subId, isDone: true),
        );
        expect(updated.valueOrNull!.subtasks.first.isDone, isTrue);

        final deleted = await delete(
          DeleteSubtaskParams(taskId: 't1', subtaskId: subId),
        );
        expect(deleted.valueOrNull!.subtasks, isEmpty);
      },
    );
  });
}
