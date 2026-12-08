import 'package:equatable/equatable.dart';

import '../../../../core/utils/date_time_utils.dart';
import '../enums/task_priority.dart';
import '../enums/task_status.dart';
import 'subtask.dart';

class TaskEntity extends Equatable {
  const TaskEntity({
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

  final String id;
  final String title;
  final String description;
  final String? projectId;
  final TaskPriority priority;
  final TaskStatus status;
  final DateTime dueDate;
  final String dueTime;
  final bool reminderEnabled;
  final int reminderOffsetMinutes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<SubtaskEntity> subtasks;

  bool get isCompleted => status == TaskStatus.completed;

  bool isOverdue(DateTime referenceToday) {
    if (isCompleted) return false;
    return DateTimeUtils.isBeforeDay(dueDate, referenceToday);
  }

  int get completedSubtaskCount => subtasks.where((s) => s.isDone).length;

  double get subtaskProgress {
    if (subtasks.isEmpty) {
      return isCompleted ? 1.0 : 0.0;
    }
    return completedSubtaskCount / subtasks.length;
  }

  TaskEntity copyWith({
    String? id,
    String? title,
    String? description,
    String? projectId,
    bool clearProjectId = false,
    TaskPriority? priority,
    TaskStatus? status,
    DateTime? dueDate,
    String? dueTime,
    bool? reminderEnabled,
    int? reminderOffsetMinutes,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<SubtaskEntity>? subtasks,
  }) {
    return TaskEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      projectId: clearProjectId ? null : (projectId ?? this.projectId),
      priority: priority ?? this.priority,
      status: status ?? this.status,
      dueDate: dueDate ?? this.dueDate,
      dueTime: dueTime ?? this.dueTime,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderOffsetMinutes:
          reminderOffsetMinutes ?? this.reminderOffsetMinutes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      subtasks: subtasks ?? this.subtasks,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        projectId,
        priority,
        status,
        dueDate,
        dueTime,
        reminderEnabled,
        reminderOffsetMinutes,
        createdAt,
        updatedAt,
        subtasks,
      ];
}
