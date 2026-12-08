import 'dart:io';

import 'package:daymark/core/error/failures.dart';
import 'package:daymark/core/storage/local_storage.dart';
import 'package:daymark/core/storage/storage_keys.dart';
import 'package:daymark/features/profile/data/datasources/profile_local_datasource.dart';
import 'package:daymark/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:daymark/features/projects/data/datasources/project_local_datasource_impl.dart';
import 'package:daymark/features/projects/data/repositories/project_repository_impl.dart';
import 'package:daymark/features/projects/domain/entities/project.dart';
import 'package:daymark/features/projects/domain/enums/project_category.dart';
import 'package:daymark/features/tasks/data/datasources/task_local_datasource_impl.dart';
import 'package:daymark/features/tasks/data/repositories/task_repository_impl.dart';
import 'package:daymark/features/tasks/domain/entities/subtask.dart';
import 'package:daymark/features/tasks/domain/entities/task.dart';
import 'package:daymark/features/tasks/domain/enums/task_priority.dart';
import 'package:daymark/features/tasks/domain/enums/task_status.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

void main() {
  late Directory tempDir;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('daymark_hive_restart_');
    Hive.init(tempDir.path);
  });

  tearDown(() async {
    await Hive.close();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  test('Critical Restart Test: persists projects, tasks, subtasks, updates, and profile across Hive close/reopen', () async {
    // Phase 1: Initial session
    final storage1 = HiveLocalStorageImpl(skipFlutterInit: true);
    await storage1.init();

    final projectRepo1 = ProjectRepositoryImpl(
      ProjectLocalDataSourceImpl(storage1),
    );
    final taskRepo1 = TaskRepositoryImpl(TaskLocalDataSourceImpl(storage1));
    final profileRepo1 = ProfileRepositoryImpl(
      ProfileLocalDataSourceImpl(storage1),
    );

    // Verify empty initial state
    expect((await projectRepo1.getAllProjects()).valueOrNull, isEmpty);
    expect((await taskRepo1.getAllTasks()).valueOrNull, isEmpty);
    expect(
      (await profileRepo1.getProfile()).valueOrNull?.hasDisplayName,
      isFalse,
    );

    // Save user display name
    await profileRepo1.saveDisplayName('Ramtin');

    // Create a project
    final project = ProjectEntity(
      id: 'p_1',
      name: 'Mobile Release',
      category: ProjectCategory.product,
      dueDate: DateTime(2026, 12, 20),
      createdAt: DateTime(2026, 12, 8),
    );
    await projectRepo1.createProject(project);

    // Create multiple tasks assigned to project, with subtasks
    final task1 = TaskEntity(
      id: 't_1',
      title: 'Verify Hive persistence',
      description: 'Run close/reopen restart test',
      projectId: 'p_1',
      priority: TaskPriority.high,
      status: TaskStatus.active,
      dueDate: DateTime(2026, 12, 9),
      dueTime: '2:30 PM',
      reminderEnabled: true,
      reminderOffsetMinutes: 15,
      createdAt: DateTime(2026, 12, 8),
      updatedAt: DateTime(2026, 12, 8),
      subtasks: const [
        SubtaskEntity(id: 's_1', title: 'Write test', isDone: true),
        SubtaskEntity(id: 's_2', title: 'Verify fields', isDone: false),
      ],
    );
    final task2 = TaskEntity(
      id: 't_2',
      title: 'Draft release notes',
      description: 'Initial draft',
      projectId: 'p_1',
      priority: TaskPriority.low,
      status: TaskStatus.active,
      dueDate: DateTime(2026, 12, 10),
      dueTime: '9:00 AM',
      reminderEnabled: false,
      reminderOffsetMinutes: 30,
      createdAt: DateTime(2026, 12, 8),
      updatedAt: DateTime(2026, 12, 8),
      subtasks: const [],
    );
    await taskRepo1.createTask(task1);
    await taskRepo1.createTask(task2);

    // Complete task1
    await taskRepo1.updateTask(task1.copyWith(status: TaskStatus.completed));

    // Update task2
    await taskRepo1.updateTask(
      task2.copyWith(
        title: 'Finalize release notes',
        description: 'Updated description',
        priority: TaskPriority.medium,
        dueTime: '4:45 PM',
        reminderEnabled: true,
        reminderOffsetMinutes: 60,
      ),
    );

    // Close all Hive boxes (simulates full app termination)
    await Hive.close();

    // Phase 2: Reinitialize Hive on the exact same directory
    Hive.init(tempDir.path);
    final storage2 = HiveLocalStorageImpl(skipFlutterInit: true);
    await storage2.init();

    final projectRepo2 = ProjectRepositoryImpl(
      ProjectLocalDataSourceImpl(storage2),
    );
    final taskRepo2 = TaskRepositoryImpl(TaskLocalDataSourceImpl(storage2));
    final profileRepo2 = ProfileRepositoryImpl(
      ProfileLocalDataSourceImpl(storage2),
    );

    // Verify all records and relationships are restored
    final restoredProfile = (await profileRepo2.getProfile()).valueOrNull!;
    expect(restoredProfile.displayName, 'Ramtin');
    expect(restoredProfile.hasCompletedOnboarding, isTrue);

    final restoredProjects = (await projectRepo2.getAllProjects()).valueOrNull!;
    expect(restoredProjects.length, 1);
    expect(restoredProjects.single.id, 'p_1');
    expect(restoredProjects.single.name, 'Mobile Release');
    expect(restoredProjects.single.category, ProjectCategory.product);
    expect(restoredProjects.single.dueDate, DateTime(2026, 12, 20));

    final restoredTasks = (await taskRepo2.getAllTasks()).valueOrNull!;
    expect(restoredTasks.length, 2);

    final t1 = restoredTasks.firstWhere((t) => t.id == 't_1');
    expect(t1.projectId, 'p_1');
    expect(t1.status, TaskStatus.completed);
    expect(t1.priority, TaskPriority.high);
    expect(t1.dueDate, DateTime(2026, 12, 9));
    expect(t1.dueTime, '2:30 PM');
    expect(t1.reminderEnabled, isTrue);
    expect(t1.reminderOffsetMinutes, 15);
    expect(t1.subtasks.length, 2);
    expect(t1.subtasks[0].isDone, isTrue);
    expect(t1.subtasks[1].isDone, isFalse);

    final t2 = restoredTasks.firstWhere((t) => t.id == 't_2');
    expect(t2.title, 'Finalize release notes');
    expect(t2.description, 'Updated description');
    expect(t2.priority, TaskPriority.medium);
    expect(t2.dueTime, '4:45 PM');
    expect(t2.reminderEnabled, isTrue);
    expect(t2.reminderOffsetMinutes, 60);
  });

  test('detects corrupted stored JSON without overwriting box', () async {
    final storage = HiveLocalStorageImpl(skipFlutterInit: true);
    await storage.init();

    // Inject invalid JSON directly into tasks box
    final box = Hive.box<dynamic>(StorageKeys.tasksBox);
    await box.put('corrupted_key', '{not-valid-json');

    final taskRepo = TaskRepositoryImpl(TaskLocalDataSourceImpl(storage));
    final result = await taskRepo.getAllTasks();

    expect(result.isFailure, isTrue);
    expect(result.failureOrNull, isA<InvalidStoredDataFailure>());
    expect(box.get('corrupted_key'), '{not-valid-json');
  });
}
