import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../tasks/domain/entities/task.dart';
import '../../../tasks/domain/repositories/task_repository.dart';

class GetTasksForCalendarDateParams extends Equatable {
  const GetTasksForCalendarDateParams({required this.date});

  final DateTime date;

  @override
  List<Object?> get props => [date];
}

class GetTasksForCalendarDate
    implements UseCase<List<TaskEntity>, GetTasksForCalendarDateParams> {
  const GetTasksForCalendarDate(this._taskRepository);

  final TaskRepository _taskRepository;

  @override
  Future<Result<List<TaskEntity>>> call(
    GetTasksForCalendarDateParams params,
  ) async {
    final result = await _taskRepository.getTasksByDate(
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
