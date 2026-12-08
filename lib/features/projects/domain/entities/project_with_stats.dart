import 'package:equatable/equatable.dart';

import '../../../tasks/domain/entities/task.dart';
import 'project.dart';

class ProjectWithStats extends Equatable {
  const ProjectWithStats({
    required this.project,
    required this.tasks,
    required this.totalTasks,
    required this.completedTasks,
    required this.progressPercent,
  });

  final ProjectEntity project;
  final List<TaskEntity> tasks;
  final int totalTasks;
  final int completedTasks;
  final int progressPercent;

  double get progressRatio =>
      totalTasks > 0 ? completedTasks / totalTasks : 0.0;

  bool get isLowProgress => totalTasks > 0 && progressPercent < 40;
  bool get isCompleted => totalTasks > 0 && progressPercent == 100;

  @override
  List<Object?> get props => [
        project,
        tasks,
        totalTasks,
        completedTasks,
        progressPercent,
      ];
}
