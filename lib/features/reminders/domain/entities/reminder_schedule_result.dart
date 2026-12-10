import 'package:equatable/equatable.dart';

enum ReminderScheduleStatus {
  scheduled,
  disabled,
  skippedPast,
  skippedInvalidTime,
  permissionDenied,
  deferredDueToPlatformLimit,
  failed,
}

class ReminderScheduleOutcome extends Equatable {
  const ReminderScheduleOutcome({
    required this.taskId,
    required this.status,
    this.scheduledAt,
  });

  final String taskId;
  final ReminderScheduleStatus status;
  final DateTime? scheduledAt;

  bool get isScheduled => status == ReminderScheduleStatus.scheduled;

  @override
  List<Object?> get props => [taskId, status, scheduledAt];
}
