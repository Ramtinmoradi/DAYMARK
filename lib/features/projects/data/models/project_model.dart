import '../../../../core/utils/date_time_utils.dart';
import '../../domain/entities/project.dart';
import '../../domain/enums/project_category.dart';

class ProjectModel {
  const ProjectModel({
    required this.id,
    required this.name,
    required this.category,
    required this.dueDate,
    required this.createdAt,
  });

  factory ProjectModel.fromJson(Map<String, dynamic> json) {
    final id = json['id']?.toString();
    final name = json['name']?.toString();
    if (id == null || id.isEmpty || name == null) {
      throw const FormatException('Invalid project JSON');
    }
    return ProjectModel(
      id: id,
      name: name,
      category: json['category']?.toString() ?? 'Product',
      dueDate: json['dueDate']?.toString(),
      createdAt: json['createdAt']?.toString() ??
          DateTimeUtils.toIsoDate(DateTimeUtils.today()),
    );
  }

  factory ProjectModel.fromEntity(ProjectEntity entity) {
    return ProjectModel(
      id: entity.id,
      name: entity.name,
      category: entity.category.label,
      dueDate: entity.dueDate != null
          ? DateTimeUtils.toIsoDate(entity.dueDate!)
          : null,
      createdAt: DateTimeUtils.toIsoDate(entity.createdAt),
    );
  }

  final String id;
  final String name;
  final String category;
  final String? dueDate;
  final String createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category,
        'dueDate': dueDate,
        'createdAt': createdAt,
      };

  ProjectEntity toEntity() {
    return ProjectEntity(
      id: id,
      name: name,
      category: ProjectCategory.fromString(category),
      dueDate: DateTimeUtils.tryParseLocalDate(dueDate),
      createdAt: DateTimeUtils.parseLocalDate(createdAt),
    );
  }
}
