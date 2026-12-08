import 'package:bloc_test/bloc_test.dart';
import 'package:daymark/core/design_system/theme/app_theme.dart';
import 'package:daymark/features/calendar/domain/entities/calendar_month_data.dart';
import 'package:daymark/features/calendar/presentation/bloc/calendar_bloc.dart';
import 'package:daymark/features/calendar/presentation/bloc/calendar_event.dart';
import 'package:daymark/features/calendar/presentation/bloc/calendar_state.dart';
import 'package:daymark/features/calendar/presentation/pages/calendar_page.dart';
import 'package:daymark/features/tasks/domain/entities/task.dart';
import 'package:daymark/features/tasks/domain/enums/task_priority.dart';
import 'package:daymark/features/tasks/domain/enums/task_status.dart';
import 'package:daymark/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCalendarBloc extends MockBloc<CalendarEvent, CalendarState>
    implements CalendarBloc {}

void main() {
  setUpAll(() {
    registerFallbackValue(const CalendarInitialized());
    registerFallbackValue(CalendarDateSelected(DateTime(2026, 12, 10)));
  });

  testWidgets('CalendarPage renders scheduled tasks and selects date on tap', (
    tester,
  ) async {
    final bloc = MockCalendarBloc();
    final selectedDate = DateTime(2026, 12, 5);
    final task = TaskEntity(
      id: 't1',
      title: 'Finalize Q4 Roadmap Deck',
      description: '',
      projectId: 'p1',
      priority: TaskPriority.high,
      status: TaskStatus.active,
      dueDate: selectedDate,
      dueTime: '4:00 PM',
      reminderEnabled: true,
      reminderOffsetMinutes: 30,
      createdAt: DateTime(2026, 12, 1),
      updatedAt: selectedDate,
      subtasks: const [],
    );

    when(() => bloc.state).thenReturn(
      CalendarLoaded(
        CalendarMonthData(
          year: 2026,
          month: 12,
          selectedDate: selectedDate,
          tasksByDateKey: {
            '2026-12-05': [task],
          },
          selectedDateTasks: [task],
          projectNamesById: const {'p1': 'Product Strategy'},
        ),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: BlocProvider<CalendarBloc>.value(
          value: bloc,
          child: const CalendarPage(),
        ),
      ),
    );

    expect(find.text('December 2026'), findsOneWidget);
    expect(find.text('1 scheduled'), findsOneWidget);
    expect(find.text('Finalize Q4 Roadmap Deck'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Day 10'));
    await tester.pump();

    verify(() => bloc.add(CalendarDateSelected(DateTime(2026, 12, 10))))
        .called(1);
  });
}
