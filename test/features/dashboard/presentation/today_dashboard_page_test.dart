import 'package:bloc_test/bloc_test.dart';
import 'package:daymark/core/design_system/theme/app_theme.dart';
import 'package:daymark/features/dashboard/domain/entities/dashboard_summary.dart';
import 'package:daymark/features/dashboard/presentation/bloc/dashboard_bloc.dart';
import 'package:daymark/features/dashboard/presentation/bloc/dashboard_event.dart';
import 'package:daymark/features/dashboard/presentation/bloc/dashboard_state.dart';
import 'package:daymark/features/dashboard/presentation/pages/today_dashboard_page.dart';
import 'package:daymark/features/tasks/domain/entities/task.dart';
import 'package:daymark/features/tasks/domain/enums/task_priority.dart';
import 'package:daymark/features/tasks/domain/enums/task_status.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockDashboardBloc extends MockBloc<DashboardEvent, DashboardState>
    implements DashboardBloc {}

void main() {
  setUpAll(() {
    registerFallbackValue(const DashboardLoadedEvent());
    registerFallbackValue(
      const DashboardTaskToggled(taskId: 't1', isCompleted: true),
    );
  });

  testWidgets(
    'TodayDashboardPage renders productivity metrics, tasks, deadlines, and toggles task',
    (tester) async {
      final bloc = MockDashboardBloc();
      final today = DateTime(2026, 12, 5);
      final activeTask = TaskEntity(
        id: 't1',
        title: 'Finalize Q4 Roadmap Deck',
        description: '',
        projectId: 'p1',
        priority: TaskPriority.high,
        status: TaskStatus.active,
        dueDate: today,
        dueTime: '4:00 PM',
        reminderEnabled: true,
        reminderOffsetMinutes: 30,
        createdAt: DateTime(2026, 12, 1),
        updatedAt: today,
        subtasks: const [],
      );
      final doneTask = TaskEntity(
        id: 't2',
        title: 'Sync Q4 Budget Forecast',
        description: '',
        projectId: 'p1',
        priority: TaskPriority.low,
        status: TaskStatus.completed,
        dueDate: today,
        dueTime: '9:00 AM',
        reminderEnabled: false,
        reminderOffsetMinutes: 30,
        createdAt: DateTime(2026, 12, 1),
        updatedAt: today,
        subtasks: const [],
      );
      final upcomingTask = TaskEntity(
        id: 't3',
        title: 'Approve Security Review',
        description: '',
        projectId: 'p2',
        priority: TaskPriority.high,
        status: TaskStatus.active,
        dueDate: DateTime(2026, 12, 7),
        dueTime: '10:00 AM',
        reminderEnabled: true,
        reminderOffsetMinutes: 60,
        createdAt: DateTime(2026, 12, 3),
        updatedAt: today,
        subtasks: const [],
      );

      when(() => bloc.state).thenReturn(
        DashboardLoaded(
          summary: DashboardSummary(
            referenceDate: today,
            todayTasks: [activeTask, doneTask],
            completedCount: 1,
            totalCount: 2,
            progressPercent: 50,
            remainingCount: 1,
            nextActiveTask: activeTask,
            upcomingDeadlines: [upcomingTask],
            urgentNotifications: [activeTask],
            notificationsRead: false,
            projectNamesById: const {
              'p1': 'Product Strategy',
              'p2': 'Annual Security Audit',
            },
          ),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: BlocProvider<DashboardBloc>.value(
            value: bloc,
            child: const TodayDashboardPage(),
          ),
        ),
      );

      expect(find.text('1 of 2 tasks done'), findsOneWidget);
      expect(find.text('50%'), findsOneWidget);
      expect(find.text('Next: 4:00 PM'), findsOneWidget);
      expect(find.text('Finalize Q4 Roadmap Deck'), findsOneWidget);
      expect(find.text('Approve Security Review'), findsOneWidget);

      await tester.tap(
        find.bySemanticsLabel('Toggle Finalize Q4 Roadmap Deck'),
      );
      await tester.pump();

      verify(
        () => bloc.add(
          const DashboardTaskToggled(taskId: 't1', isCompleted: true),
        ),
      ).called(1);
    },
  );
}
