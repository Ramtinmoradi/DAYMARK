import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../entities/task.dart';
import '../enums/task_status.dart';
import '../repositories/task_repository.dart';

class RestoreTaskParams extends Equatable {
  const RestoreTaskParams({required this.taskId});

  final String taskId;

  @override
  List<Object?> get props => [taskId];
}

class RestoreTask implements UseCase<TaskEntity, RestoreTaskParams> {
  const RestoreTask(this._repository);

  final TaskRepository _repository;

  @override
  Future<Result<TaskEntity>> call(RestoreTaskParams params) async {
    final existingResult = await _repository.getTaskById(params.taskId);
    return existingResult.fold(
      onFailure: ResultFailure.new,
      onSuccess: (task) {
        final updated = task.copyWith(
          status: TaskStatus.active,
          updatedAt: DateTimeUtils.today(),
        );
        return _repository.updateTask(updated);
      },
    );
  }
}
