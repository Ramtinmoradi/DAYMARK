import 'package:daymark/core/result/result.dart';
import 'package:daymark/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:daymark/features/dashboard/domain/usecases/get_dashboard_summary.dart';
import 'package:daymark/features/tasks/domain/entities/task.dart';
import 'package:daymark/features/tasks/domain/enums/task_priority.dart';
import 'package:daymark/features/tasks/domain/enums/task_status.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../profile/profile_test.dart';
import '../../projects/domain/project_usecases_test.dart';
import '../../tasks/domain/task_usecases_test.dart';

class FakeDashboardRepository implements DashboardRepository {
  bool read = false;

  @override
  Future<Result<bool>> areNotificationsRead() async => Success(read);

  @override
  Future<Result<void>> markNotificationsRead() async {
    read = true;
    return const Success(null);
  }
}

void main() {
  late FakeTaskRepository taskRepo;
  late FakeProjectRepository projectRepo;
  late FakeDashboardRepository dashboardRepo;
  late FakeProfileRepository profileRepo;
  late GetDashboardSummary getDashboardSummary;

  setUp(() {
    taskRepo = FakeTaskRepository();
    projectRepo = FakeProjectRepository();
    dashboardRepo = FakeDashboardRepository();
    profileRepo = FakeProfileRepository();
    getDashboardSummary = GetDashboardSummary(
      taskRepo,
      projectRepo,
      dashboardRepo,
      profileRepo,
    );
  });

  test(
    'calculates zeroed metrics and null displayName when storage is empty',
    () async {
      final today = DateTime(2026, 12, 8);
      final result = await getDashboardSummary(
        GetDashboardSummaryParams(referenceDate: today),
      );

      expect(result.isSuccess, isTrue);
      final summary = result.valueOrNull!;
      expect(summary.totalCount, 0);
      expect(summary.completedCount, 0);
      expect(summary.remainingCount, 0);
      expect(summary.progressPercent, 0);
      expect(summary.nextActiveTask, isNull);
      expect(summary.todayTasks, isEmpty);
      expect(summary.upcomingDeadlines, isEmpty);
      expect(summary.urgentNotifications, isEmpty);
      expect(summary.isAllTodayComplete, isFalse);
      expect(summary.displayName, isNull);
    },
  );

  test('calculates accurate metrics and includes saved displayName', () async {
    await profileRepo.saveDisplayName('Ramtin');
    final today = DateTime(2026, 12, 8);
    taskRepo.store.addAll([
      TaskEntity(
        id: 't1',
        title: 'Morning Standup',
        description: '',
        projectId: null,
        priority: TaskPriority.medium,
        status: TaskStatus.completed,
        dueDate: today,
        dueTime: '9:00 AM',
        reminderEnabled: false,
        reminderOffsetMinutes: 30,
        createdAt: today,
        updatedAt: today,
        subtasks: const [],
      ),
      TaskEntity(
        id: 't2',
        title: 'Design Review',
        description: '',
        projectId: null,
        priority: TaskPriority.high,
        status: TaskStatus.active,
        dueDate: today,
        dueTime: '2:30 PM',
        reminderEnabled: true,
        reminderOffsetMinutes: 15,
        createdAt: today,
        updatedAt: today,
        subtasks: const [],
      ),
      TaskEntity(
        id: 't3',
        title: 'Release Prep',
        description: '',
        projectId: null,
        priority: TaskPriority.high,
        status: TaskStatus.active,
        dueDate: DateTime(2026, 12, 10),
        dueTime: '11:00 AM',
        reminderEnabled: false,
        reminderOffsetMinutes: 30,
        createdAt: today,
        updatedAt: today,
        subtasks: const [],
      ),
    ]);

    final result = await getDashboardSummary(
      GetDashboardSummaryParams(referenceDate: today),
    );

    expect(result.isSuccess, isTrue);
    final summary = result.valueOrNull!;
    expect(summary.displayName, 'Ramtin');
    expect(summary.totalCount, 2);
    expect(summary.completedCount, 1);
    expect(summary.remainingCount, 1);
    expect(summary.progressPercent, 50);
    expect(summary.nextActiveTask?.id, 't2');
    expect(summary.upcomingDeadlines.map((t) => t.id), ['t3']);
    expect(summary.urgentNotifications.length, 2);
  });
}
