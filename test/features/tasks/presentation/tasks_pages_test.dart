import 'package:bloc_test/bloc_test.dart';
import 'package:daymark/core/design_system/theme/app_theme.dart';
import 'package:daymark/features/tasks/domain/entities/task.dart';
import 'package:daymark/features/tasks/domain/enums/task_filter.dart';
import 'package:daymark/features/tasks/domain/enums/task_priority.dart';
import 'package:daymark/features/tasks/domain/enums/task_sort.dart';
import 'package:daymark/features/tasks/domain/enums/task_status.dart';
import 'package:daymark/features/tasks/presentation/bloc/create_task/create_task_bloc.dart';
import 'package:daymark/features/tasks/presentation/bloc/create_task/create_task_event.dart';
import 'package:daymark/features/tasks/presentation/bloc/create_task/create_task_state.dart';
import 'package:daymark/features/tasks/presentation/bloc/task_detail/task_detail_bloc.dart';
import 'package:daymark/features/tasks/presentation/bloc/task_detail/task_detail_event.dart';
import 'package:daymark/features/tasks/presentation/bloc/task_detail/task_detail_state.dart';
import 'package:daymark/features/tasks/presentation/bloc/task_list/task_list_bloc.dart';
import 'package:daymark/features/tasks/presentation/bloc/task_list/task_list_event.dart';
import 'package:daymark/features/tasks/presentation/bloc/task_list/task_list_state.dart';
import 'package:daymark/features/tasks/presentation/pages/all_tasks_page.dart';
import 'package:daymark/features/tasks/presentation/pages/create_task_page.dart';
import 'package:daymark/features/tasks/presentation/pages/task_details_page.dart';
import 'package:daymark/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockTaskListBloc extends MockBloc<TaskListEvent, TaskListState>
    implements TaskListBloc {}

class MockCreateTaskBloc extends MockBloc<CreateTaskEvent, CreateTaskState>
    implements CreateTaskBloc {}

class MockTaskDetailBloc extends MockBloc<TaskDetailEvent, TaskDetailState>
    implements TaskDetailBloc {}

void main() {
  setUpAll(() {
    registerFallbackValue(const TaskListLoadedEvent());
    registerFallbackValue(const TaskListFilterChanged(TaskFilter.completed));
    registerFallbackValue(const CreateTaskInitialized());
    registerFallbackValue(
      CreateTaskSubmitted(
        title: '',
        description: '',
        projectId: null,
        priority: TaskPriority.high,
        dueDate: DateTime(2026, 12, 6),
        dueTime: '10:30 AM',
        reminderEnabled: true,
        reminderOffsetMinutes: 30,
      ),
    );
  });

  testWidgets('AllTasksPage renders tasks and dispatches filter events', (
    tester,
  ) async {
    final bloc = MockTaskListBloc();
    final task = TaskEntity(
      id: 't1',
      title: 'Review API Auth Spec',
      description: '',
      projectId: 'p2',
      priority: TaskPriority.medium,
      status: TaskStatus.active,
      dueDate: DateTime(2026, 12, 5),
      dueTime: '2:30 PM',
      reminderEnabled: true,
      reminderOffsetMinutes: 15,
      createdAt: DateTime(2026, 12, 1),
      updatedAt: DateTime(2026, 12, 5),
      subtasks: const [],
    );

    when(() => bloc.state).thenReturn(
      TaskListLoaded(
        tasks: [task],
        allTasksCount: 1,
        activeCount: 1,
        upcomingCount: 1,
        completedCount: 0,
        filter: TaskFilter.all,
        sort: TaskSort.dueDate,
        searchQuery: '',
        projectNamesById: const {'p2': 'Enterprise Onboarding'},
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: BlocProvider<TaskListBloc>.value(
          value: bloc,
          child: const AllTasksPage(),
        ),
      ),
    );

    expect(find.text('All Tasks'), findsOneWidget);
    expect(find.text('Review API Auth Spec'), findsOneWidget);

    await tester.tap(find.text('Completed (0)'));
    await tester.pump();

    verify(() => bloc.add(const TaskListFilterChanged(TaskFilter.completed)))
        .called(1);
  });

  testWidgets('CreateTaskPage shows validation error and dispatches submit', (
    tester,
  ) async {
    final bloc = MockCreateTaskBloc();
    when(() => bloc.state).thenReturn(
      const CreateTaskState(
        status: CreateTaskStatus.ready,
        validationError: 'Please enter a task title before creating.',
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: BlocProvider<CreateTaskBloc>.value(
          value: bloc,
          child: const CreateTaskPage(),
        ),
      ),
    );

    expect(
      find.text('Please enter a task title before creating.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Create Task'));
    await tester.pump();

    verify(() => bloc.add(any<CreateTaskSubmitted>())).called(1);
  });

  testWidgets('TaskDetailsPage renders Task Not Found for invalid task ID', (
    tester,
  ) async {
    final bloc = MockTaskDetailBloc();
    when(() => bloc.state).thenReturn(const TaskDetailNotFound());

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: BlocProvider<TaskDetailBloc>.value(
          value: bloc,
          child: const TaskDetailsPage(taskId: 'invalid_id'),
        ),
      ),
    );

    expect(find.text('Task Not Found'), findsOneWidget);
    expect(find.text('Return to All Tasks'), findsOneWidget);
  });
}
