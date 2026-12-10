import 'package:equatable/equatable.dart';

import '../../../tasks/domain/entities/task.dart';

class DashboardSummary extends Equatable {
  const DashboardSummary({
    required this.referenceDate,
    required this.todayTasks,
    required this.completedCount,
    required this.totalCount,
    required this.progressPercent,
    required this.remainingCount,
    required this.nextActiveTask,
    required this.upcomingDeadlines,
    required this.urgentNotifications,
    required this.notificationsRead,
    required this.projectNamesById,
    this.upcomingAlertSignature = '',
    this.displayName,
  });

  final DateTime referenceDate;
  final List<TaskEntity> todayTasks;
  final int completedCount;
  final int totalCount;
  final int progressPercent;
  final int remainingCount;
  final TaskEntity? nextActiveTask;
  final List<TaskEntity> upcomingDeadlines;
  final List<TaskEntity> urgentNotifications;
  final bool notificationsRead;
  final String upcomingAlertSignature;
  final Map<String, String> projectNamesById;
  final String? displayName;

  bool get isAllTodayComplete => totalCount > 0 && remainingCount == 0;
  double get progressRatio =>
      totalCount > 0 ? completedCount / totalCount : 0.0;

  @override
  List<Object?> get props => [
    referenceDate,
    todayTasks,
    completedCount,
    totalCount,
    progressPercent,
    remainingCount,
    nextActiveTask,
    upcomingDeadlines,
    urgentNotifications,
    notificationsRead,
    upcomingAlertSignature,
    projectNamesById,
    displayName,
  ];
}
