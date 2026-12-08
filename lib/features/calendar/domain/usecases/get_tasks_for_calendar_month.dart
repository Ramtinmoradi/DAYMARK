import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../projects/domain/repositories/project_repository.dart';
import '../../../tasks/domain/entities/task.dart';
import '../../../tasks/domain/repositories/task_repository.dart';
import '../entities/calendar_month_data.dart';

class GetTasksForCalendarMonthParams extends Equatable {
  const GetTasksForCalendarMonthParams({
    required this.year,
    required this.month,
    required this.selectedDate,
  });

  final int year;
  final int month;
  final DateTime selectedDate;

  @override
  List<Object?> get props => [year, month, selectedDate];
}

class GetTasksForCalendarMonth
    implements UseCase<CalendarMonthData, GetTasksForCalendarMonthParams> {
  const GetTasksForCalendarMonth(this._taskRepository, this._projectRepository);

  final TaskRepository _taskRepository;
  final ProjectRepository _projectRepository;

  @override
  Future<Result<CalendarMonthData>> call(
    GetTasksForCalendarMonthParams params,
  ) async {
    final tasksResult = await _taskRepository.getAllTasks();
    if (tasksResult.isFailure) {
      return ResultFailure(tasksResult.failureOrNull!);
    }

    final projectsResult = await _projectRepository.getAllProjects();
    if (projectsResult.isFailure) {
      return ResultFailure(projectsResult.failureOrNull!);
    }

    final tasks = tasksResult.valueOrNull ?? const [];
    final projects = projectsResult.valueOrNull ?? const [];
    final projectNamesById = {for (final p in projects) p.id: p.name};

    final grouped = <String, List<TaskEntity>>{};
    for (final task in tasks) {
      final key = DateTimeUtils.toIsoDate(task.dueDate);
      grouped.putIfAbsent(key, () => []).add(task);
    }

    for (final entry in grouped.entries) {
      entry.value.sort(
        (a, b) =>
            DateTimeUtils.to24Hour(a.dueTime)
                .compareTo(DateTimeUtils.to24Hour(b.dueTime)),
      );
    }

    final normalizedSelected = DateTimeUtils.dateOnly(params.selectedDate);
    final selectedKey = DateTimeUtils.toIsoDate(normalizedSelected);
    final selectedTasks = grouped[selectedKey] ?? const [];

    return Success(
      CalendarMonthData(
        year: params.year,
        month: params.month,
        selectedDate: normalizedSelected,
        tasksByDateKey: grouped,
        selectedDateTasks: selectedTasks,
        projectNamesById: projectNamesById,
      ),
    );
  }
}
