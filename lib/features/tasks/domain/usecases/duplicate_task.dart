import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../entities/task.dart';
import '../enums/task_status.dart';
import '../repositories/task_repository.dart';

class DuplicateTaskParams extends Equatable {
  const DuplicateTaskParams({required this.taskId});

  final String taskId;

  @override
  List<Object?> get props => [taskId];
}

class DuplicateTask implements UseCase<TaskEntity, DuplicateTaskParams> {
  DuplicateTask(this._repository, {Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final TaskRepository _repository;
  final Uuid _uuid;

  @override
  Future<Result<TaskEntity>> call(DuplicateTaskParams params) async {
    final existingResult = await _repository.getTaskById(params.taskId);
    return existingResult.fold(
      onFailure: ResultFailure.new,
      onSuccess: (task) {
        final today = DateTimeUtils.today();
        final duplicated = task.copyWith(
          id: 't_${_uuid.v4()}',
          title: '${task.title} (Copy)',
          status: TaskStatus.active,
          createdAt: today,
          updatedAt: today,
          subtasks: task.subtasks
              .map((s) => s.copyWith(id: 's_${_uuid.v4()}'))
              .toList(),
        );
        return _repository.createTask(duplicated);
      },
    );
  }
}
