import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../tasks/domain/repositories/task_repository.dart';
import '../repositories/project_repository.dart';

class DeleteProjectParams extends Equatable {
  const DeleteProjectParams({required this.projectId});

  final String projectId;

  @override
  List<Object?> get props => [projectId];
}

/// Deletes a project and safely moves all associated tasks to Unassigned
/// (`projectId = null`). If deleting the project fails after task reassignment,
/// the moved tasks are rolled back to their original project to prevent a
/// partial/inconsistent state.
class DeleteProject implements UseCase<void, DeleteProjectParams> {
  const DeleteProject(this._projectRepository, this._taskRepository);

  final ProjectRepository _projectRepository;
  final TaskRepository _taskRepository;

  @override
  Future<Result<void>> call(DeleteProjectParams params) async {
    if (params.projectId.trim().isEmpty) {
      return const ResultFailure(ProjectNotFoundFailure());
    }

    final reassignResult = await _taskRepository.moveProjectTasksToUnassigned(
      params.projectId,
    );
    if (reassignResult.isFailure) {
      return ResultFailure(
        ProjectDeletionFailure(
          reassignResult.failureOrNull?.message ??
              'Unable to move project tasks to Unassigned.',
        ),
      );
    }

    final movedTaskIds = reassignResult.valueOrNull ?? const <String>[];
    final deleteResult = await _projectRepository.deleteProject(
      params.projectId,
    );

    if (deleteResult.isFailure && movedTaskIds.isNotEmpty) {
      await _taskRepository.restoreTasksProject(movedTaskIds, params.projectId);
    }

    return deleteResult;
  }
}
