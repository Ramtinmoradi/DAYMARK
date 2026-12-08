import '../../domain/entities/subtask.dart';

class SubtaskModel {
  const SubtaskModel({
    required this.id,
    required this.title,
    required this.isDone,
  });

  factory SubtaskModel.fromJson(Map<String, dynamic> json) {
    final id = json['id']?.toString();
    final title = json['title']?.toString();
    if (id == null || id.isEmpty || title == null) {
      throw const FormatException('Invalid subtask JSON');
    }
    return SubtaskModel(
      id: id,
      title: title,
      isDone: json['done'] == true || json['isDone'] == true,
    );
  }

  factory SubtaskModel.fromEntity(SubtaskEntity entity) {
    return SubtaskModel(
      id: entity.id,
      title: entity.title,
      isDone: entity.isDone,
    );
  }

  final String id;
  final String title;
  final bool isDone;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'done': isDone,
      };

  SubtaskEntity toEntity() => SubtaskEntity(
        id: id,
        title: title,
        isDone: isDone,
      );
}
