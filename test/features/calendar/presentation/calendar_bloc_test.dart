import 'package:bloc_test/bloc_test.dart';
import 'package:daymark/core/result/result.dart';
import 'package:daymark/features/calendar/domain/entities/calendar_month_data.dart';
import 'package:daymark/features/calendar/domain/usecases/get_tasks_for_calendar_month.dart';
import 'package:daymark/features/calendar/presentation/bloc/calendar_bloc.dart';
import 'package:daymark/features/calendar/presentation/bloc/calendar_event.dart';
import 'package:daymark/features/calendar/presentation/bloc/calendar_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockGetTasksForCalendarMonth extends Mock
    implements GetTasksForCalendarMonth {}

void main() {
  setUpAll(() {
    registerFallbackValue(
      GetTasksForCalendarMonthParams(
        year: 2026,
        month: 12,
        selectedDate: DateTime(2026, 12, 5),
      ),
    );
  });

  late MockGetTasksForCalendarMonth getMonth;

  setUp(() {
    getMonth = MockGetTasksForCalendarMonth();
  });

  blocTest<CalendarBloc, CalendarState>(
    'synchronizes selectedDate when navigating to next month with fewer days',
    build: () {
      when(() => getMonth(any())).thenAnswer((invocation) async {
        final params =
            invocation.positionalArguments.first
                as GetTasksForCalendarMonthParams;
        return Success(
          CalendarMonthData(
            year: params.year,
            month: params.month,
            selectedDate: params.selectedDate,
            tasksByDateKey: const {},
            selectedDateTasks: const [],
            projectNamesById: const {},
          ),
        );
      });
      return CalendarBloc(getTasksForCalendarMonth: getMonth);
    },
    act: (bloc) async {
      bloc.add(CalendarInitialized(initialDate: DateTime(2026, 1, 31)));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const CalendarNextMonthRequested());
    },
    expect: () => [
      const CalendarLoading(),
      isA<CalendarLoaded>().having(
        (s) => s.data.selectedDate,
        'jan31',
        DateTime(2026, 1, 31),
      ),
      isA<CalendarLoaded>().having(
        (s) => s.data.selectedDate,
        'feb28',
        DateTime(2026, 2, 28),
      ),
    ],
  );
}
