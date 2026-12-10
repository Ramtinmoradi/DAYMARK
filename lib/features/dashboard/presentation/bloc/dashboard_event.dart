import 'package:equatable/equatable.dart';

import '../../../tasks/domain/entities/task.dart';

sealed class DashboardEvent extends Equatable {
  const DashboardEvent();

  @override
  List<Object?> get props => [];
}

final class DashboardLoadedEvent extends DashboardEvent {
  const DashboardLoadedEvent({this.referenceDate});

  final DateTime? referenceDate;

  @override
  List<Object?> get props => [referenceDate];
}

final class DashboardTasksChanged extends DashboardEvent {
  const DashboardTasksChanged(this.tasks);

  final List<TaskEntity> tasks;

  @override
  List<Object?> get props => [tasks];
}

final class DashboardRefreshFailed extends DashboardEvent {
  const DashboardRefreshFailed(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

final class DashboardTaskToggled extends DashboardEvent {
  const DashboardTaskToggled({required this.taskId, required this.isCompleted});

  final String taskId;
  final bool isCompleted;

  @override
  List<Object?> get props => [taskId, isCompleted];
}

final class DashboardNotificationsMarkedRead extends DashboardEvent {
  const DashboardNotificationsMarkedRead();
}
