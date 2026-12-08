import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../entities/project.dart';
import '../enums/project_category.dart';
import '../repositories/project_repository.dart';

class CreateProjectParams extends Equatable {
  const CreateProjectParams({
    required this.name,
    required this.category,
    this.dueDate,
  });

  final String name;
  final ProjectCategory category;
  final DateTime? dueDate;

  @override
  List<Object?> get props => [name, category, dueDate];
}

class CreateProject implements UseCase<ProjectEntity, CreateProjectParams> {
  CreateProject(this._repository, {Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final ProjectRepository _repository;
  final Uuid _uuid;

  @override
  Future<Result<ProjectEntity>> call(CreateProjectParams params) async {
    final trimmed = params.name.trim();
    if (trimmed.isEmpty) {
      return const ResultFailure(
        ValidationFailure('Please enter a project name.'),
      );
    }

    final today = DateTimeUtils.today();
    final project = ProjectEntity(
      id: 'p_${_uuid.v4()}',
      name: trimmed,
      category: params.category,
      dueDate: params.dueDate != null
          ? DateTimeUtils.dateOnly(params.dueDate!)
          : DateTimeUtils.addDays(today, 14),
      createdAt: today,
    );

    return _repository.createProject(project);
  }
}
