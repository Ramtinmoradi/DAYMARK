import 'package:bloc_test/bloc_test.dart';
import 'package:daymark/core/error/failures.dart';
import 'package:daymark/core/result/result.dart';
import 'package:daymark/core/usecase/usecase.dart';
import 'package:daymark/features/dashboard/domain/entities/dashboard_summary.dart';
import 'package:daymark/features/dashboard/domain/usecases/get_dashboard_summary.dart';
import 'package:daymark/features/dashboard/domain/usecases/mark_notifications_read.dart';
import 'package:daymark/features/dashboard/presentation/bloc/dashboard_bloc.dart';
import 'package:daymark/features/dashboard/presentation/bloc/dashboard_event.dart';
import 'package:daymark/features/dashboard/presentation/bloc/dashboard_state.dart';
import 'package:daymark/features/tasks/domain/usecases/complete_task.dart';
import 'package:daymark/features/tasks/domain/usecases/restore_task.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockGetDashboardSummary extends Mock implements GetDashboardSummary {}

class MockCompleteTask extends Mock implements CompleteTask {}

class MockRestoreTask extends Mock implements RestoreTask {}

class MockMarkNotificationsRead extends Mock
    implements MarkNotificationsRead {}

void main() {
  setUpAll(() {
    registerFallbackValue(const GetDashboardSummaryParams());
    registerFallbackValue(const NoParams());
  });

  late MockGetDashboardSummary getSummary;
  late MockCompleteTask completeTask;
  late MockRestoreTask restoreTask;
  late MockMarkNotificationsRead markRead;

  setUp(() {
    getSummary = MockGetDashboardSummary();
    completeTask = MockCompleteTask();
    restoreTask = MockRestoreTask();
    markRead = MockMarkNotificationsRead();
  });

  blocTest<DashboardBloc, DashboardState>(
    'emits [DashboardLoading, DashboardLoaded] on DashboardLoadedEvent',
    build: () {
      when(() => getSummary(any())).thenAnswer(
        (_) async => Success(
          DashboardSummary(
            referenceDate: DateTime(2026, 12, 5),
            todayTasks: const [],
            completedCount: 0,
            totalCount: 0,
            progressPercent: 0,
            remainingCount: 0,
            nextActiveTask: null,
            upcomingDeadlines: const [],
            urgentNotifications: const [],
            notificationsRead: false,
            projectNamesById: const {},
          ),
        ),
      );
      return DashboardBloc(
        getDashboardSummary: getSummary,
        completeTask: completeTask,
        restoreTask: restoreTask,
        markNotificationsRead: markRead,
      );
    },
    act: (bloc) => bloc.add(const DashboardLoadedEvent()),
    expect: () => [
      const DashboardLoading(),
      isA<DashboardLoaded>(),
    ],
  );

  blocTest<DashboardBloc, DashboardState>(
    'emits [DashboardLoading, DashboardError] on failure',
    build: () {
      when(() => getSummary(any())).thenAnswer(
        (_) async => const ResultFailure(StorageUnavailableFailure()),
      );
      return DashboardBloc(
        getDashboardSummary: getSummary,
        completeTask: completeTask,
        restoreTask: restoreTask,
        markNotificationsRead: markRead,
      );
    },
    act: (bloc) => bloc.add(const DashboardLoadedEvent()),
    expect: () => [
      const DashboardLoading(),
      isA<DashboardError>(),
    ],
  );
}
