import 'package:equatable/equatable.dart';

class ReminderNotificationAction extends Equatable {
  const ReminderNotificationAction({required this.id, required this.title});

  final String id;
  final String title;

  @override
  List<Object?> get props => [id, title];
}
