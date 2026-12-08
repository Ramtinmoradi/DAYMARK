import '../../../../core/utils/date_time_utils.dart';
import '../../domain/entities/task.dart';
import '../../domain/enums/task_priority.dart';
import '../../domain/enums/task_status.dart';
import 'subtask_model.dart';

class TaskModel {
  const TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.projectId,
    required this.priority,
    required this.status,
    required this.dueDate,
    required this.dueTime,
    required this.reminderEnabled,
    required this.reminderOffsetMinutes,
    required this.createdAt,
    required this.updatedAt,
    required this.subtasks,
  });

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    final id = json['id']?.toString();
    final title = json['title']?.toString();
    final dueDateIso = json['dueDate']?.toString();
    if (id == null || id.isEmpty || title == null || dueDateIso == null) {
      throw const FormatException('Invalid task JSON');
    }

    final rawSubtasks = json['subtasks'];
    final subtasks = <SubtaskModel>[];
    if (rawSubtasks is List) {
      for (final item in rawSubtasks) {
        if (item is Map) {
          subtasks.add(
            SubtaskModel.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    return TaskModel(
      id: id,
      title: title,
      description: json['description']?.toString() ?? '',
      projectId: json['projectId']?.toString(),
      priority: json['priority']?.toString() ?? 'Medium',
      status: json['status']?.toString() ?? 'Active',
      dueDate: dueDateIso,
      dueTime: json['dueTime']?.toString() ?? '10:30 AM',
      reminderEnabled: json['reminderEnabled'] == true,
      reminderOffsetMinutes: (json['reminderOffsetMinutes'] as num?)?.toInt() ?? 30,
      createdAt: json['createdAt']?.toString() ?? dueDateIso,
      updatedAt: json['updatedAt']?.toString() ?? dueDateIso,
      subtasks: subtasks,
    );
  }

  factory TaskModel.fromEntity(TaskEntity entity) {
    return TaskModel(
      id: entity.id,
      title: entity.title,
      description: entity.description,
      projectId: entity.projectId,
      priority: entity.priority.label,
      status: entity.status.label,
      dueDate: DateTimeUtils.toIsoDate(entity.dueDate),
      dueTime: entity.dueTime,
      reminderEnabled: entity.reminderEnabled,
      reminderOffsetMinutes: entity.reminderOffsetMinutes,
      createdAt: DateTimeUtils.toIsoDate(entity.createdAt),
      updatedAt: DateTimeUtils.toIsoDate(entity.updatedAt),
      subtasks: entity.subtasks.map(SubtaskModel.fromEntity).toList(),
    );
  }

  final String id;
  final String title;
  final String description;
  final String? projectId;
  final String priority;
  final String status;
  final String dueDate;
  final String dueTime;
  final bool reminderEnabled;
  final int reminderOffsetMinutes;
  final String createdAt;
  final String updatedAt;
  final List<SubtaskModel> subtasks;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'projectId': projectId,
        'priority': priority,
        'status': status,
        'dueDate': dueDate,
        'dueTime': dueTime,
        'reminderEnabled': reminderEnabled,
        'reminderOffsetMinutes': reminderOffsetMinutes,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
        'subtasks': subtasks.map((s) => s.toJson()).toList(),
      };

  TaskEntity toEntity() {
    return TaskEntity(
      id: id,
      title: title,
      description: description,
      projectId: projectId,
      priority: TaskPriority.fromString(priority),
      status: TaskStatus.fromString(status),
      dueDate: DateTimeUtils.parseLocalDate(dueDate),
      dueTime: dueTime,
      reminderEnabled: reminderEnabled,
      reminderOffsetMinutes: reminderOffsetMinutes,
      createdAt: DateTimeUtils.parseLocalDate(createdAt),
      updatedAt: DateTimeUtils.parseLocalDate(updatedAt),
      subtasks: subtasks.map((s) => s.toEntity()).toList(),
    );
  }
}
