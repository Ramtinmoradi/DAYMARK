import 'package:equatable/equatable.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../tasks/domain/entities/task.dart';
import '../../../tasks/domain/repositories/task_repository.dart';

class GetUpcomingDeadlinesParams extends Equatable {
  const GetUpcomingDeadlinesParams({
    this.referenceDate,
    this.daysAhead = AppConstants.upcomingWindowDays,
  });

  final DateTime? referenceDate;
  final int daysAhead;

  @override
  List<Object?> get props => [referenceDate, daysAhead];
}

class GetUpcomingDeadlines
    implements UseCase<List<TaskEntity>, GetUpcomingDeadlinesParams> {
  const GetUpcomingDeadlines(this._taskRepository);

  final TaskRepository _taskRepository;

  @override
  Future<Result<List<TaskEntity>>> call(
    GetUpcomingDeadlinesParams params,
  ) async {
    final result = await _taskRepository.getAllTasks();
    return result.fold(
      onFailure: ResultFailure.new,
      onSuccess: (tasks) {
        final today = DateTimeUtils.dateOnly(
          params.referenceDate ?? DateTime.now(),
        );
        final limit = DateTimeUtils.addDays(today, params.daysAhead);
        final upcoming =
            tasks.where((t) {
              if (t.isCompleted) return false;
              final d = DateTimeUtils.dateOnly(t.dueDate);
              return d.isAfter(today) && !d.isAfter(limit);
            }).toList()..sort((a, b) {
              final keyA =
                  '${DateTimeUtils.toIsoDate(a.dueDate)}T${DateTimeUtils.to24Hour(a.dueTime)}';
              final keyB =
                  '${DateTimeUtils.toIsoDate(b.dueDate)}T${DateTimeUtils.to24Hour(b.dueTime)}';
              return keyA.compareTo(keyB);
            });
        return Success(upcoming);
      },
    );
  }
}
