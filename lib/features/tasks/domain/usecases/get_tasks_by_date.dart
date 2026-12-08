import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../entities/task.dart';
import '../repositories/task_repository.dart';

class GetTasksByDateParams extends Equatable {
  const GetTasksByDateParams({required this.date});

  final DateTime date;

  @override
  List<Object?> get props => [date];
}

class GetTasksByDate
    implements UseCase<List<TaskEntity>, GetTasksByDateParams> {
  const GetTasksByDate(this._repository);

  final TaskRepository _repository;

  @override
  Future<Result<List<TaskEntity>>> call(GetTasksByDateParams params) async {
    final result = await _repository.getTasksByDate(
      DateTimeUtils.dateOnly(params.date),
    );
    return result.fold(
      onFailure: ResultFailure.new,
      onSuccess: (tasks) {
        final sorted = [...tasks]
          ..sort(
            (a, b) =>
                DateTimeUtils.to24Hour(a.dueTime)
                    .compareTo(DateTimeUtils.to24Hour(b.dueTime)),
          );
        return Success(sorted);
      },
    );
  }
}
