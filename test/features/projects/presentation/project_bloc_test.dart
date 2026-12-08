import 'package:bloc_test/bloc_test.dart';
import 'package:daymark/core/result/result.dart';
import 'package:daymark/core/usecase/usecase.dart';
import 'package:daymark/features/projects/domain/entities/project.dart';
import 'package:daymark/features/projects/domain/entities/project_with_stats.dart';
import 'package:daymark/features/projects/domain/enums/project_category.dart';
import 'package:daymark/features/projects/domain/usecases/create_project.dart';
import 'package:daymark/features/projects/domain/usecases/delete_project.dart';
import 'package:daymark/features/projects/domain/usecases/get_all_projects.dart';
import 'package:daymark/features/projects/domain/usecases/update_project.dart';
import 'package:daymark/features/projects/presentation/bloc/project_bloc.dart';
import 'package:daymark/features/projects/presentation/bloc/project_event.dart';
import 'package:daymark/features/projects/presentation/bloc/project_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockGetAllProjects extends Mock implements GetAllProjects {}

class MockCreateProject extends Mock implements CreateProject {}

class MockUpdateProject extends Mock implements UpdateProject {}

class MockDeleteProject extends Mock implements DeleteProject {}

void main() {
  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const DeleteProjectParams(projectId: 'p1'));
  });

  final p1 = ProjectWithStats(
    project: ProjectEntity(
      id: 'p1',
      name: 'Product Strategy',
      category: ProjectCategory.product,
      dueDate: DateTime(2026, 12, 12),
      createdAt: DateTime(2026, 12, 5),
    ),
    tasks: const [],
    totalTasks: 0,
    completedTasks: 0,
    progressPercent: 0,
  );
  final p2 = ProjectWithStats(
    project: ProjectEntity(
      id: 'p2',
      name: 'Enterprise Onboarding',
      category: ProjectCategory.client,
      dueDate: DateTime(2026, 12, 18),
      createdAt: DateTime(2026, 12, 5),
    ),
    tasks: const [],
    totalTasks: 0,
    completedTasks: 0,
    progressPercent: 0,
  );

  late MockGetAllProjects getAllProjects;
  late MockCreateProject createProject;
  late MockUpdateProject updateProject;
  late MockDeleteProject deleteProject;

  setUp(() {
    getAllProjects = MockGetAllProjects();
    createProject = MockCreateProject();
    updateProject = MockUpdateProject();
    deleteProject = MockDeleteProject();
  });

  blocTest<ProjectBloc, ProjectState>(
    'loads projects and filters by selected category',
    build: () {
      when(() => getAllProjects(any())).thenAnswer(
        (_) async => Success(
          ProjectsOverviewData(
            projects: [p1, p2],
            totalTasks: 0,
            completedTasks: 0,
            overallProgressPercent: 0,
          ),
        ),
      );
      return ProjectBloc(
        getAllProjects: getAllProjects,
        createProject: createProject,
        updateProject: updateProject,
        deleteProject: deleteProject,
      );
    },
    act: (bloc) async {
      bloc.add(const ProjectsLoadedEvent());
      await Future<void>.delayed(Duration.zero);
      bloc.add(const ProjectCategorySelected(ProjectCategory.client));
    },
    expect: () => [
      const ProjectLoading(),
      isA<ProjectsLoaded>().having(
        (s) => s.visibleProjects.length,
        'visibleProjects',
        2,
      ),
      isA<ProjectsLoaded>()
          .having((s) => s.visibleProjects.length, 'visibleProjects', 1)
          .having(
            (s) => s.selectedCategory,
            'selectedCategory',
            ProjectCategory.client,
          ),
    ],
  );
}
