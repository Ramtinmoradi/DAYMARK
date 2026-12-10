import 'package:equatable/equatable.dart';

enum ReminderPermissionState {
  notRequested,
  granted,
  denied,
  permanentlyDenied,
  unsupported,
}

class ReminderPermissionInfo extends Equatable {
  const ReminderPermissionInfo({
    required this.state,
    required this.exactAlarmsGranted,
  });

  final ReminderPermissionState state;
  final bool exactAlarmsGranted;

  bool get isGranted => state == ReminderPermissionState.granted;

  @override
  List<Object?> get props => [state, exactAlarmsGranted];
}
