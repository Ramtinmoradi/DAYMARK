import 'package:daymark/core/error/failures.dart';
import 'package:daymark/core/result/result.dart';
import 'package:daymark/features/projects/domain/repositories/project_repository.dart';
import 'package:daymark/features/projects/domain/usecases/delete_project.dart';
import 'package:daymark/features/tasks/domain/repositories/task_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockProjectRepository extends Mock implements ProjectRepository {}

class _MockTaskRepository extends Mock implements TaskRepository {}

void main() {
  late _MockProjectRepository projectRepo;
  late _MockTaskRepository taskRepo;
  late DeleteProject deleteProject;

  setUp(() {
    projectRepo = _MockProjectRepository();
    taskRepo = _MockTaskRepository();
    deleteProject = DeleteProject(projectRepo, taskRepo);
  });

  test(
    'moves project tasks to Unassigned and deletes project on success',
    () async {
      when(() => taskRepo.moveProjectTasksToUnassigned('p_1'))
          .thenAnswer((_) async => const Success(['t_1', 't_2']));
      when(() => projectRepo.deleteProject('p_1'))
          .thenAnswer((_) async => const Success(null));

      final result = await deleteProject(
        const DeleteProjectParams(projectId: 'p_1'),
      );

      expect(result.isSuccess, isTrue);
      verify(() => taskRepo.moveProjectTasksToUnassigned('p_1')).called(1);
      verify(() => projectRepo.deleteProject('p_1')).called(1);
      verifyNever(() => taskRepo.restoreTasksProject(any(), any()));
    },
  );

  test(
    'rolls back moved tasks if deleteProject fails after reassignment',
    () async {
      when(() => taskRepo.moveProjectTasksToUnassigned('p_1'))
          .thenAnswer((_) async => const Success(['t_1', 't_2']));
      when(() => projectRepo.deleteProject('p_1')).thenAnswer(
        (_) async =>
            const ResultFailure(StorageUnavailableFailure('Disk error')),
      );
      when(() => taskRepo.restoreTasksProject(['t_1', 't_2'], 'p_1'))
          .thenAnswer((_) async => const Success(null));

      final result = await deleteProject(
        const DeleteProjectParams(projectId: 'p_1'),
      );

      expect(result.isFailure, isTrue);
      verify(() => taskRepo.restoreTasksProject(['t_1', 't_2'], 'p_1'))
          .called(1);
    },
  );
}
