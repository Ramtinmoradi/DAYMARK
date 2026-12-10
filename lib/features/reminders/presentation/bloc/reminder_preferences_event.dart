import 'package:equatable/equatable.dart';

sealed class ReminderPreferencesEvent extends Equatable {
  const ReminderPreferencesEvent();

  @override
  List<Object?> get props => [];
}

final class ReminderPreferencesLoadRequested extends ReminderPreferencesEvent {
  const ReminderPreferencesLoadRequested();
}

final class ReminderPreferencesDurationChanged
    extends ReminderPreferencesEvent {
  const ReminderPreferencesDurationChanged(this.minutes);

  final int minutes;

  @override
  List<Object?> get props => [minutes];
}
