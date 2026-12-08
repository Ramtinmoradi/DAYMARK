import 'package:equatable/equatable.dart';

import '../../domain/entities/project_with_stats.dart';
import '../../domain/enums/project_category.dart';

sealed class ProjectState extends Equatable {
  const ProjectState();

  @override
  List<Object?> get props => [];
}

final class ProjectInitial extends ProjectState {
  const ProjectInitial();
}

final class ProjectLoading extends ProjectState {
  const ProjectLoading();
}

final class ProjectsLoaded extends ProjectState {
  const ProjectsLoaded({
    required this.allProjects,
    required this.visibleProjects,
    required this.totalTasks,
    required this.completedTasks,
    required this.overallProgressPercent,
    this.selectedCategory,
    this.operationError,
    this.operationSuccessMessage,
  });

  final List<ProjectWithStats> allProjects;
  final List<ProjectWithStats> visibleProjects;
  final int totalTasks;
  final int completedTasks;
  final int overallProgressPercent;
  final ProjectCategory? selectedCategory;
  final String? operationError;
  final String? operationSuccessMessage;

  ProjectsLoaded copyWith({
    List<ProjectWithStats>? allProjects,
    List<ProjectWithStats>? visibleProjects,
    int? totalTasks,
    int? completedTasks,
    int? overallProgressPercent,
    ProjectCategory? selectedCategory,
    bool clearSelectedCategory = false,
    String? operationError,
    bool clearOperationError = false,
    String? operationSuccessMessage,
    bool clearOperationSuccessMessage = false,
  }) {
    return ProjectsLoaded(
      allProjects: allProjects ?? this.allProjects,
      visibleProjects: visibleProjects ?? this.visibleProjects,
      totalTasks: totalTasks ?? this.totalTasks,
      completedTasks: completedTasks ?? this.completedTasks,
      overallProgressPercent:
          overallProgressPercent ?? this.overallProgressPercent,
      selectedCategory: clearSelectedCategory
          ? null
          : (selectedCategory ?? this.selectedCategory),
      operationError:
          clearOperationError ? null : (operationError ?? this.operationError),
      operationSuccessMessage: clearOperationSuccessMessage
          ? null
          : (operationSuccessMessage ?? this.operationSuccessMessage),
    );
  }

  @override
  List<Object?> get props => [
        allProjects,
        visibleProjects,
        totalTasks,
        completedTasks,
        overallProgressPercent,
        selectedCategory,
        operationError,
        operationSuccessMessage,
      ];
}

final class ProjectError extends ProjectState {
  const ProjectError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
