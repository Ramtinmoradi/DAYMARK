import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/date_time_utils.dart';
import '../../domain/entities/calendar_month_data.dart';
import '../../domain/usecases/get_tasks_for_calendar_month.dart';
import 'calendar_event.dart';
import 'calendar_state.dart';

class CalendarBloc extends Bloc<CalendarEvent, CalendarState> {
  CalendarBloc({
    required this._getTasksForCalendarMonth,
  })  : super(const CalendarInitial()) {
    on<CalendarInitialized>(_onInitialized);
    on<CalendarDateSelected>(_onDateSelected);
    on<CalendarPreviousMonthRequested>(_onPreviousMonth);
    on<CalendarNextMonthRequested>(_onNextMonth);
    on<CalendarTodayRequested>(_onTodayRequested);
  }

  final GetTasksForCalendarMonth _getTasksForCalendarMonth;

  late int _viewYear;
  late int _viewMonth;
  late DateTime _selectedDate;

  Future<void> _onInitialized(
    CalendarInitialized event,
    Emitter<CalendarState> emit,
  ) async {
    final anchor = DateTimeUtils.dateOnly(event.initialDate ?? DateTime.now());
    _viewYear = anchor.year;
    _viewMonth = anchor.month;
    _selectedDate = anchor;
    if (state is CalendarInitial) {
      emit(const CalendarLoading());
    }
    await _loadAndEmit(emit);
  }

  Future<void> _onDateSelected(
    CalendarDateSelected event,
    Emitter<CalendarState> emit,
  ) async {
    _selectedDate = DateTimeUtils.dateOnly(event.date);
    _viewYear = _selectedDate.year;
    _viewMonth = _selectedDate.month;

    final current = state;
    if (current is CalendarLoaded) {
      final key = DateTimeUtils.toIsoDate(_selectedDate);
      final dayTasks = current.data.tasksByDateKey[key] ?? const [];
      emit(
        CalendarLoaded(
          CalendarMonthData(
            year: _viewYear,
            month: _viewMonth,
            selectedDate: _selectedDate,
            tasksByDateKey: current.data.tasksByDateKey,
            selectedDateTasks: dayTasks,
            projectNamesById: current.data.projectNamesById,
          ),
        ),
      );
      return;
    }

    await _loadAndEmit(emit);
  }

  Future<void> _onPreviousMonth(
    CalendarPreviousMonthRequested event,
    Emitter<CalendarState> emit,
  ) async {
    _viewMonth--;
    if (_viewMonth < 1) {
      _viewMonth = 12;
      _viewYear--;
    }
    _syncSelectedDateToMonth();
    await _loadAndEmit(emit);
  }

  Future<void> _onNextMonth(
    CalendarNextMonthRequested event,
    Emitter<CalendarState> emit,
  ) async {
    _viewMonth++;
    if (_viewMonth > 12) {
      _viewMonth = 1;
      _viewYear++;
    }
    _syncSelectedDateToMonth();
    await _loadAndEmit(emit);
  }

  Future<void> _onTodayRequested(
    CalendarTodayRequested event,
    Emitter<CalendarState> emit,
  ) async {
    final today = DateTimeUtils.today();
    _viewYear = today.year;
    _viewMonth = today.month;
    _selectedDate = today;
    await _loadAndEmit(emit);
  }

  void _syncSelectedDateToMonth() {
    final maxDay = DateTimeUtils.daysInMonth(_viewYear, _viewMonth);
    final clampedDay = math.min(_selectedDate.day, maxDay);
    _selectedDate = DateTime(_viewYear, _viewMonth, clampedDay);
  }

  Future<void> _loadAndEmit(Emitter<CalendarState> emit) async {
    final result = await _getTasksForCalendarMonth(
      GetTasksForCalendarMonthParams(
        year: _viewYear,
        month: _viewMonth,
        selectedDate: _selectedDate,
      ),
    );
    result.fold(
      onFailure: (failure) => emit(CalendarError(failure.message)),
      onSuccess: (data) => emit(CalendarLoaded(data)),
    );
  }
}
