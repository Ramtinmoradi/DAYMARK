import 'package:equatable/equatable.dart';

sealed class CalendarEvent extends Equatable {
  const CalendarEvent();

  @override
  List<Object?> get props => [];
}

final class CalendarInitialized extends CalendarEvent {
  const CalendarInitialized({this.initialDate});

  final DateTime? initialDate;

  @override
  List<Object?> get props => [initialDate];
}

final class CalendarDateSelected extends CalendarEvent {
  const CalendarDateSelected(this.date);

  final DateTime date;

  @override
  List<Object?> get props => [date];
}

final class CalendarPreviousMonthRequested extends CalendarEvent {
  const CalendarPreviousMonthRequested();
}

final class CalendarNextMonthRequested extends CalendarEvent {
  const CalendarNextMonthRequested();
}

final class CalendarTodayRequested extends CalendarEvent {
  const CalendarTodayRequested();
}
