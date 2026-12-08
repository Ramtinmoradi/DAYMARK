import 'package:daymark/core/error/failures.dart';
import 'package:daymark/core/result/result.dart';
import 'package:daymark/core/usecase/usecase.dart';
import 'package:daymark/features/projects/domain/entities/project.dart';
import 'package:daymark/features/projects/domain/enums/project_category.dart';
import 'package:daymark/features/projects/domain/repositories/project_repository.dart';
import 'package:daymark/features/projects/domain/usecases/create_project.dart';
import 'package:daymark/features/projects/domain/usecases/delete_project.dart';
import 'package:daymark/features/projects/domain/usecases/get_all_projects.dart';
import 'package:daymark/features/tasks/domain/entities/task.dart';
import 'package:daymark/features/tasks/domain/enums/task_priority.dart';
import 'package:daymark/features/tasks/domain/enums/task_status.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../tasks/domain/task_usecases_test.dart';

class FakeProjectRepository implements ProjectRepository {
  final List<ProjectEntity> store = [];

  @override
  Future<Result<ProjectEntity>> createProject(ProjectEntity project) async {
    store.add(project);
    return Success(project);
  }

  @override
  Future<Result<void>> deleteProject(String id) async {
    final before = store.length;
    store.removeWhere((p) => p.id == id);
    if (store.length == before) {
      return const ResultFailure(ProjectNotFoundFailure());
    }
    return const Success(null);
  }

  @override
  Future<Result<List<ProjectEntity>>> getAllProjects() async =>
      Success([...store]);

  @override
  Future<Result<ProjectEntity>> getProjectById(String id) async {
    for (final p in store) {
      if (p.id == id) return Success(p);
    }
    return const ResultFailure(ProjectNotFoundFailure());
  }

  @override
  Future<Result<ProjectEntity>> updateProject(ProjectEntity project) async {
    final idx = store.indexWhere((p) => p.id == project.id);
    if (idx == -1) return const ResultFailure(ProjectNotFoundFailure());
    store[idx] = project;
    return Success(project);
  }
}

void main() {
  late FakeProjectRepository projectRepo;
  late FakeTaskRepository taskRepo;

  setUp(() {
    projectRepo = FakeProjectRepository();
    taskRepo = FakeTaskRepository();
  });

  test('CreateProject validates empty name', () async {
    final create = CreateProject(projectRepo);
    final res = await create(
      const CreateProjectParams(name: '   ', category: ProjectCategory.product),
    );
    expect(res.isFailure, isTrue);
    expect(res.failureOrNull, isA<ValidationFailure>());
  });

  test(
    'DeleteProject moves assigned tasks to Unassigned (projectId = null)',
    () async {
      projectRepo.store.add(
        ProjectEntity(
          id: 'p1',
          name: 'Product Strategy',
          category: ProjectCategory.product,
          dueDate: DateTime(2026, 12, 12),
          createdAt: DateTime(2026, 12, 5),
        ),
      );
      taskRepo.store.add(
        TaskEntity(
          id: 't1',
          title: 'Task in p1',
          description: '',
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
        ),
      );

      final deleteProject = DeleteProject(projectRepo, taskRepo);
      final res = await deleteProject(
        const DeleteProjectParams(projectId: 'p1'),
      );

      expect(res.isSuccess, isTrue);
      expect(projectRepo.store, isEmpty);
      expect(taskRepo.store.single.projectId, isNull);
    },
  );

  test(
    'GetAllProjects computes per-project and overall task progress',
    () async {
      projectRepo.store.add(
        ProjectEntity(
          id: 'p1',
          name: 'Product Strategy',
          category: ProjectCategory.product,
          dueDate: DateTime(2026, 12, 12),
          createdAt: DateTime(2026, 12, 5),
        ),
      );
      taskRepo.store.addAll([
        TaskEntity(
          id: 't1',
          title: 'Done task',
          description: '',
          projectId: 'p1',
          priority: TaskPriority.low,
          status: TaskStatus.completed,
          dueDate: DateTime(2026, 12, 5),
          dueTime: '9:00 AM',
          reminderEnabled: false,
          reminderOffsetMinutes: 30,
          createdAt: DateTime(2026, 12, 1),
          updatedAt: DateTime(2026, 12, 5),
          subtasks: const [],
        ),
        TaskEntity(
          id: 't2',
          title: 'Active task',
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
      ]);

      final getAll = GetAllProjects(projectRepo, taskRepo);
      final res = await getAll(const NoParams());
      expect(res.isSuccess, isTrue);
      final overview = res.valueOrNull!;
      expect(overview.totalTasks, 2);
      expect(overview.completedTasks, 1);
      expect(overview.overallProgressPercent, 50);
      expect(overview.projects.single.progressPercent, 50);
    },
  );
}
