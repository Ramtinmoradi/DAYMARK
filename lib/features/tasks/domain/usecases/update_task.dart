import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../entities/task.dart';
import '../repositories/task_repository.dart';

class UpdateTaskParams extends Equatable {
  const UpdateTaskParams({required this.task});

  final TaskEntity task;

  @override
  List<Object?> get props => [task];
}

class UpdateTask implements UseCase<TaskEntity, UpdateTaskParams> {
  const UpdateTask(this._repository);

  final TaskRepository _repository;

  @override
  Future<Result<TaskEntity>> call(UpdateTaskParams params) async {
    final trimmedTitle = params.task.title.trim();
    if (trimmedTitle.isEmpty) {
      return const ResultFailure(
        ValidationFailure('Task title cannot be empty.'),
      );
    }

    final updated = params.task.copyWith(
      title: trimmedTitle,
      description: params.task.description.trim(),
      dueDate: DateTimeUtils.dateOnly(params.task.dueDate),
      updatedAt: DateTimeUtils.today(),
    );

    return _repository.updateTask(updated);
  }
}
