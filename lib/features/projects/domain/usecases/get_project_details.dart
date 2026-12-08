import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../tasks/domain/repositories/task_repository.dart';
import '../entities/project_with_stats.dart';
import '../repositories/project_repository.dart';

class GetProjectDetailsParams extends Equatable {
  const GetProjectDetailsParams({required this.projectId});

  final String projectId;

  @override
  List<Object?> get props => [projectId];
}

class GetProjectDetails
    implements UseCase<ProjectWithStats, GetProjectDetailsParams> {
  const GetProjectDetails(this._projectRepository, this._taskRepository);

  final ProjectRepository _projectRepository;
  final TaskRepository _taskRepository;

  @override
  Future<Result<ProjectWithStats>> call(GetProjectDetailsParams params) async {
    if (params.projectId.trim().isEmpty) {
      return const ResultFailure(ProjectNotFoundFailure());
    }

    final projectResult = await _projectRepository.getProjectById(
      params.projectId,
    );
    if (projectResult.isFailure) {
      return ResultFailure(projectResult.failureOrNull!);
    }

    final tasksResult = await _taskRepository.getAllTasks();
    if (tasksResult.isFailure) {
      return ResultFailure(tasksResult.failureOrNull!);
    }

    final project = projectResult.valueOrNull!;
    final pTasks = (tasksResult.valueOrNull ?? const [])
        .where((t) => t.projectId == project.id)
        .toList();
    final pDone = pTasks.where((t) => t.isCompleted).length;
    final pTotal = pTasks.length;
    final pct = pTotal > 0 ? ((pDone / pTotal) * 100).round() : 0;

    return Success(
      ProjectWithStats(
        project: project,
        tasks: pTasks,
        totalTasks: pTotal,
        completedTasks: pDone,
        progressPercent: pct,
      ),
    );
  }
}
