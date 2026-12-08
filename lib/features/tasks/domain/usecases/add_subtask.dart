import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../entities/subtask.dart';
import '../entities/task.dart';
import '../repositories/task_repository.dart';

class AddSubtaskParams extends Equatable {
  const AddSubtaskParams({
    required this.taskId,
    required this.title,
  });

  final String taskId;
  final String title;

  @override
  List<Object?> get props => [taskId, title];
}

class AddSubtask implements UseCase<TaskEntity, AddSubtaskParams> {
  AddSubtask(this._repository, {Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final TaskRepository _repository;
  final Uuid _uuid;

  @override
  Future<Result<TaskEntity>> call(AddSubtaskParams params) async {
    final trimmed = params.title.trim();
    if (trimmed.isEmpty) {
      return const ResultFailure(
        ValidationFailure('Subtask title cannot be empty.'),
      );
    }

    final existingResult = await _repository.getTaskById(params.taskId);
    return existingResult.fold(
      onFailure: ResultFailure.new,
      onSuccess: (task) {
        final newSubtask = SubtaskEntity(
          id: 's_${_uuid.v4()}',
          title: trimmed,
          isDone: false,
        );
        final updated = task.copyWith(
          subtasks: [...task.subtasks, newSubtask],
          updatedAt: DateTimeUtils.today(),
        );
        return _repository.updateTask(updated);
      },
    );
  }
}
