import 'package:equatable/equatable.dart';

import '../../domain/entities/calendar_month_data.dart';

sealed class CalendarState extends Equatable {
  const CalendarState();

  @override
  List<Object?> get props => [];
}

final class CalendarInitial extends CalendarState {
  const CalendarInitial();
}

final class CalendarLoading extends CalendarState {
  const CalendarLoading();
}

final class CalendarLoaded extends CalendarState {
  const CalendarLoaded(this.data);

  final CalendarMonthData data;

  @override
  List<Object?> get props => [data];
}

final class CalendarError extends CalendarState {
  const CalendarError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
