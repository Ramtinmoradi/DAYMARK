import 'package:equatable/equatable.dart';

enum NotificationInteractionType { tap, done, snooze }

class NotificationInteraction extends Equatable {
  const NotificationInteraction({
    required this.notificationId,
    required this.taskId,
    required this.type,
  });

  final int notificationId;
  final String taskId;
  final NotificationInteractionType type;

  @override
  List<Object?> get props => [notificationId, taskId, type];
}
