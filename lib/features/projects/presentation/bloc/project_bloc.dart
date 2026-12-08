import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecase/usecase.dart';
import '../../domain/enums/project_category.dart';
import '../../domain/usecases/create_project.dart';
import '../../domain/usecases/delete_project.dart';
import '../../domain/usecases/get_all_projects.dart';
import '../../domain/usecases/update_project.dart';
import 'project_event.dart';
import 'project_state.dart';

class ProjectBloc extends Bloc<ProjectEvent, ProjectState> {
  ProjectBloc({
    required this._getAllProjects,
    required this._createProject,
    required this._updateProject,
    required this._deleteProject,
  }) : super(const ProjectInitial()) {
    on<ProjectsLoadedEvent>(_onLoaded);
    on<ProjectCategorySelected>(_onCategorySelected);
    on<ProjectCreated>(_onCreated);
    on<ProjectUpdated>(_onUpdated);
    on<ProjectDeleted>(_onDeleted);
  }

  final GetAllProjects _getAllProjects;
  final CreateProject _createProject;
  final UpdateProject _updateProject;
  final DeleteProject _deleteProject;

  ProjectCategory? _selectedCategory;

  Future<void> _onLoaded(
    ProjectsLoadedEvent event,
    Emitter<ProjectState> emit,
  ) async {
    if (state is ProjectInitial) {
      emit(const ProjectLoading());
    }
    await _reloadAndEmit(emit);
  }

  Future<void> _onCategorySelected(
    ProjectCategorySelected event,
    Emitter<ProjectState> emit,
  ) async {
    _selectedCategory = event.category;
    final current = state;
    if (current is ProjectsLoaded) {
      final filtered = _selectedCategory == null
          ? current.allProjects
          : current.allProjects
                .where((p) => p.project.category == _selectedCategory)
                .toList();
      emit(
        current.copyWith(
          visibleProjects: filtered,
          selectedCategory: _selectedCategory,
          clearSelectedCategory: _selectedCategory == null,
          clearOperationError: true,
          clearOperationSuccessMessage: true,
        ),
      );
      return;
    }
    await _reloadAndEmit(emit);
  }

  Future<void> _onCreated(
    ProjectCreated event,
    Emitter<ProjectState> emit,
  ) async {
    final current = state;
    final result = await _createProject(
      CreateProjectParams(
        name: event.name,
        category: event.category,
        dueDate: event.dueDate,
      ),
    );
    if (result.isFailure) {
      if (current is ProjectsLoaded) {
        emit(
          current.copyWith(
            operationError: result.failureOrNull?.message,
            clearOperationSuccessMessage: true,
          ),
        );
      } else {
        emit(ProjectError(result.failureOrNull!.message));
      }
      return;
    }
    await _reloadAndEmit(emit, successMessage: 'Project created');
  }

  Future<void> _onUpdated(
    ProjectUpdated event,
    Emitter<ProjectState> emit,
  ) async {
    final current = state;
    final result = await _updateProject(
      UpdateProjectParams(project: event.project),
    );
    if (result.isFailure) {
      if (current is ProjectsLoaded) {
        emit(
          current.copyWith(
            operationError: result.failureOrNull?.message,
            clearOperationSuccessMessage: true,
          ),
        );
      } else {
        emit(ProjectError(result.failureOrNull!.message));
      }
      return;
    }
    await _reloadAndEmit(emit, successMessage: 'Project updated');
  }

  Future<void> _onDeleted(
    ProjectDeleted event,
    Emitter<ProjectState> emit,
  ) async {
    final current = state;
    final result = await _deleteProject(
      DeleteProjectParams(projectId: event.projectId),
    );
    if (result.isFailure) {
      if (current is ProjectsLoaded) {
        emit(
          current.copyWith(
            operationError: result.failureOrNull?.message,
            clearOperationSuccessMessage: true,
          ),
        );
      } else {
        emit(ProjectError(result.failureOrNull!.message));
      }
      return;
    }
    await _reloadAndEmit(
      emit,
      successMessage: 'Project deleted. Tasks moved to Unassigned.',
    );
  }

  Future<void> _reloadAndEmit(
    Emitter<ProjectState> emit, {
    String? successMessage,
  }) async {
    final result = await _getAllProjects(const NoParams());
    result.fold(
      onFailure: (failure) => emit(ProjectError(failure.message)),
      onSuccess: (overview) {
        final visible = _selectedCategory == null
            ? overview.projects
            : overview.projects
                  .where((p) => p.project.category == _selectedCategory)
                  .toList();
        emit(
          ProjectsLoaded(
            allProjects: overview.projects,
            visibleProjects: visible,
            totalTasks: overview.totalTasks,
            completedTasks: overview.completedTasks,
            overallProgressPercent: overview.overallProgressPercent,
            selectedCategory: _selectedCategory,
            operationSuccessMessage: successMessage,
          ),
        );
      },
    );
  }
}
