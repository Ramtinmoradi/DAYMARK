import 'package:equatable/equatable.dart';

import '../../../domain/enums/task_priority.dart';

sealed class CreateTaskEvent extends Equatable {
  const CreateTaskEvent();

  @override
  List<Object?> get props => [];
}

final class CreateTaskInitialized extends CreateTaskEvent {
  const CreateTaskInitialized({this.initialDate});

  final DateTime? initialDate;

  @override
  List<Object?> get props => [initialDate];
}

final class CreateTaskSubmitted extends CreateTaskEvent {
  const CreateTaskSubmitted({
    required this.title,
    required this.description,
    required this.projectId,
    required this.priority,
    required this.dueDate,
    required this.dueTime,
    required this.reminderEnabled,
    required this.reminderOffsetMinutes,
  });

  final String title;
  final String description;
  final String? projectId;
  final TaskPriority priority;
  final DateTime dueDate;
  final String dueTime;
  final bool reminderEnabled;
  final int reminderOffsetMinutes;

  @override
  List<Object?> get props => [
        title,
        description,
        projectId,
        priority,
        dueDate,
        dueTime,
        reminderEnabled,
        reminderOffsetMinutes,
      ];
}
