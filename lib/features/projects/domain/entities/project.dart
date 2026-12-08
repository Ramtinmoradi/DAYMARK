import 'package:equatable/equatable.dart';

import '../enums/project_category.dart';

class ProjectEntity extends Equatable {
  const ProjectEntity({
    required this.id,
    required this.name,
    required this.category,
    required this.dueDate,
    required this.createdAt,
  });

  final String id;
  final String name;
  final ProjectCategory category;
  final DateTime? dueDate;
  final DateTime createdAt;

  ProjectEntity copyWith({
    String? id,
    String? name,
    ProjectCategory? category,
    DateTime? dueDate,
    bool clearDueDate = false,
    DateTime? createdAt,
  }) {
    return ProjectEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [id, name, category, dueDate, createdAt];
}
