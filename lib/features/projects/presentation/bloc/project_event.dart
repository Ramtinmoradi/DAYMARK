import 'package:equatable/equatable.dart';

import '../../domain/entities/project.dart';
import '../../domain/enums/project_category.dart';

sealed class ProjectEvent extends Equatable {
  const ProjectEvent();

  @override
  List<Object?> get props => [];
}

final class ProjectsLoadedEvent extends ProjectEvent {
  const ProjectsLoadedEvent();
}

final class ProjectCategorySelected extends ProjectEvent {
  const ProjectCategorySelected(this.category);

  /// `null` represents "All" categories.
  final ProjectCategory? category;

  @override
  List<Object?> get props => [category];
}

final class ProjectCreated extends ProjectEvent {
  const ProjectCreated({
    required this.name,
    required this.category,
    this.dueDate,
  });

  final String name;
  final ProjectCategory category;
  final DateTime? dueDate;

  @override
  List<Object?> get props => [name, category, dueDate];
}

final class ProjectUpdated extends ProjectEvent {
  const ProjectUpdated(this.project);

  final ProjectEntity project;

  @override
  List<Object?> get props => [project];
}

final class ProjectDeleted extends ProjectEvent {
  const ProjectDeleted(this.projectId);

  final String projectId;

  @override
  List<Object?> get props => [projectId];
}
