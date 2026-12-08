import 'package:equatable/equatable.dart';

import '../../../tasks/domain/entities/task.dart';

class CalendarMonthData extends Equatable {
  const CalendarMonthData({
    required this.year,
    required this.month,
    required this.selectedDate,
    required this.tasksByDateKey,
    required this.selectedDateTasks,
    required this.projectNamesById,
  });

  final int year;
  final int month;
  final DateTime selectedDate;
  final Map<String, List<TaskEntity>> tasksByDateKey;
  final List<TaskEntity> selectedDateTasks;
  final Map<String, String> projectNamesById;

  @override
  List<Object?> get props => [
        year,
        month,
        selectedDate,
        tasksByDateKey,
        selectedDateTasks,
        projectNamesById,
      ];
}
