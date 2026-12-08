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
/// (`projectId = null`) so tasks never become orphaned or inaccessible.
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

    return _projectRepository.deleteProject(params.projectId);
  }
}
