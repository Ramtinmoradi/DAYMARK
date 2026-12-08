import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../entities/task.dart';
import '../enums/task_filter.dart';
import '../enums/task_priority.dart';
import '../enums/task_sort.dart';
import '../enums/task_status.dart';
import '../repositories/task_repository.dart';

class FilterTasksParams extends Equatable {
  const FilterTasksParams({
    this.filter = TaskFilter.all,
    this.sort = TaskSort.dueDate,
    this.query = '',
    this.priorityFilter,
    this.statusFilter,
    this.projectIdFilter,
    this.dateFilter,
    this.projectNamesById = const {},
    this.referenceToday,
  });

  final TaskFilter filter;
  final TaskSort sort;
  final String query;
  final TaskPriority? priorityFilter;
  final TaskStatus? statusFilter;
  final String? projectIdFilter;
  final DateTime? dateFilter;
  final Map<String, String> projectNamesById;
  final DateTime? referenceToday;

  @override
  List<Object?> get props => [
        filter,
        sort,
        query,
        priorityFilter,
        statusFilter,
        projectIdFilter,
        dateFilter,
        projectNamesById,
        referenceToday,
      ];
}

class FilterTasks implements UseCase<List<TaskEntity>, FilterTasksParams> {
  const FilterTasks(this._repository);

  final TaskRepository _repository;

  @override
  Future<Result<List<TaskEntity>>> call(FilterTasksParams params) async {
    final result = await _repository.getAllTasks();
    return result.fold(
      onFailure: ResultFailure.new,
      onSuccess: (tasks) {
        final today =
            DateTimeUtils.dateOnly(params.referenceToday ?? DateTime.now());
        final q = params.query.trim().toLowerCase();

        final filtered = tasks.where((t) {
          if (params.filter == TaskFilter.upcoming &&
              (t.isCompleted || DateTimeUtils.isBeforeDay(t.dueDate, today))) {
            return false;
          }
          if (params.filter == TaskFilter.completed && !t.isCompleted) {
            return false;
          }
          if (params.priorityFilter != null &&
              t.priority != params.priorityFilter) {
            return false;
          }
          if (params.statusFilter != null && t.status != params.statusFilter) {
            return false;
          }
          if (params.projectIdFilter != null &&
              t.projectId != params.projectIdFilter) {
            return false;
          }
          if (params.dateFilter != null &&
              !DateTimeUtils.isSameDay(t.dueDate, params.dateFilter!)) {
            return false;
          }
          if (q.isNotEmpty) {
            final projectName = t.projectId != null
                ? (params.projectNamesById[t.projectId!] ?? 'Unassigned')
                : 'Unassigned';
            final haystack = [
              t.title,
              t.description,
              projectName,
              DateTimeUtils.toIsoDate(t.dueDate),
              DateTimeUtils.formatShortDate(t.dueDate),
              t.priority.label,
              t.status.label,
            ].join(' ').toLowerCase();
            if (!haystack.contains(q)) return false;
          }
          return true;
        }).toList();

        filtered.sort((a, b) {
          if (params.sort == TaskSort.priority) {
            final diff = a.priority.sortRank.compareTo(b.priority.sortRank);
            if (diff != 0) return diff;
          }
          final keyA =
              '${DateTimeUtils.toIsoDate(a.dueDate)}T${DateTimeUtils.to24Hour(a.dueTime)}';
          final keyB =
              '${DateTimeUtils.toIsoDate(b.dueDate)}T${DateTimeUtils.to24Hour(b.dueTime)}';
          return keyA.compareTo(keyB);
        });

        return Success(filtered);
      },
    );
  }
}
