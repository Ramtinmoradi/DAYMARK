import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../entities/project.dart';
import '../repositories/project_repository.dart';

class UpdateProjectParams extends Equatable {
  const UpdateProjectParams({required this.project});

  final ProjectEntity project;

  @override
  List<Object?> get props => [project];
}

class UpdateProject implements UseCase<ProjectEntity, UpdateProjectParams> {
  const UpdateProject(this._repository);

  final ProjectRepository _repository;

  @override
  Future<Result<ProjectEntity>> call(UpdateProjectParams params) async {
    final trimmed = params.project.name.trim();
    if (trimmed.isEmpty) {
      return const ResultFailure(
        ValidationFailure('Please enter a project name.'),
      );
    }

    final updated = params.project.copyWith(
      name: trimmed,
      dueDate: params.project.dueDate != null
          ? DateTimeUtils.dateOnly(params.project.dueDate!)
          : null,
    );

    return _repository.updateProject(updated);
  }
}
