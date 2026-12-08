import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../tasks/domain/entities/task.dart';
import '../../../tasks/domain/repositories/task_repository.dart';
import '../entities/project_with_stats.dart';
import '../repositories/project_repository.dart';

class ProjectsOverviewData extends Equatable {
  const ProjectsOverviewData({
    required this.projects,
    required this.totalTasks,
    required this.completedTasks,
    required this.overallProgressPercent,
  });

  final List<ProjectWithStats> projects;
  final int totalTasks;
  final int completedTasks;
  final int overallProgressPercent;

  @override
  List<Object?> get props => [
        projects,
        totalTasks,
        completedTasks,
        overallProgressPercent,
      ];
}

class GetAllProjects implements UseCase<ProjectsOverviewData, NoParams> {
  const GetAllProjects(this._projectRepository, this._taskRepository);

  final ProjectRepository _projectRepository;
  final TaskRepository _taskRepository;

  @override
  Future<Result<ProjectsOverviewData>> call(NoParams params) async {
    final projectsResult = await _projectRepository.getAllProjects();
    if (projectsResult.isFailure) {
      return ResultFailure(projectsResult.failureOrNull!);
    }

    final tasksResult = await _taskRepository.getAllTasks();
    if (tasksResult.isFailure) {
      return ResultFailure(tasksResult.failureOrNull!);
    }

    final projects = projectsResult.valueOrNull ?? const [];
    final tasks = tasksResult.valueOrNull ?? const [];

    final tasksByProject = <String, List<TaskEntity>>{};
    for (final task in tasks) {
      final pid = task.projectId;
      if (pid != null) {
        tasksByProject.putIfAbsent(pid, () => []).add(task);
      }
    }

    final enriched = projects.map((project) {
      final pTasks = tasksByProject[project.id] ?? const [];
      final pDone = pTasks.where((t) => t.isCompleted).length;
      final pTotal = pTasks.length;
      final pct = pTotal > 0 ? ((pDone / pTotal) * 100).round() : 0;
      return ProjectWithStats(
        project: project,
        tasks: pTasks,
        totalTasks: pTotal,
        completedTasks: pDone,
        progressPercent: pct,
      );
    }).toList();

    final totalTasks = tasks.length;
    final completedTasks = tasks.where((t) => t.isCompleted).length;
    final overallPct =
        totalTasks > 0 ? ((completedTasks / totalTasks) * 100).round() : 0;

    return Success(
      ProjectsOverviewData(
        projects: enriched,
        totalTasks: totalTasks,
        completedTasks: completedTasks,
        overallProgressPercent: overallPct,
      ),
    );
  }
}
