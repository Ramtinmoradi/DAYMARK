import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../entities/task.dart';
import '../repositories/task_repository.dart';

class SearchTasksParams extends Equatable {
  const SearchTasksParams({
    required this.query,
    this.projectNamesById = const {},
  });

  final String query;
  final Map<String, String> projectNamesById;

  @override
  List<Object?> get props => [query, projectNamesById];
}

class SearchTasks implements UseCase<List<TaskEntity>, SearchTasksParams> {
  const SearchTasks(this._repository);

  final TaskRepository _repository;

  @override
  Future<Result<List<TaskEntity>>> call(SearchTasksParams params) async {
    final result = await _repository.getAllTasks();
    return result.fold(
      onFailure: ResultFailure.new,
      onSuccess: (tasks) {
        final q = params.query.trim().toLowerCase();
        if (q.isEmpty) return Success(tasks);
        final matched = tasks.where((t) {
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
          return haystack.contains(q);
        }).toList();
        return Success(matched);
      },
    );
  }
}
