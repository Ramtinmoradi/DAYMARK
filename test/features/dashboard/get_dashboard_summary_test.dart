import 'package:daymark/core/result/result.dart';
import 'package:daymark/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:daymark/features/dashboard/domain/usecases/get_dashboard_summary.dart';
import 'package:daymark/features/profile/domain/entities/user_profile.dart';
import 'package:daymark/features/profile/domain/repositories/profile_repository.dart';
import 'package:daymark/features/projects/domain/repositories/project_repository.dart';
import 'package:daymark/features/tasks/domain/entities/task.dart';
import 'package:daymark/features/tasks/domain/enums/task_priority.dart';
import 'package:daymark/features/tasks/domain/enums/task_status.dart';
import 'package:daymark/features/tasks/domain/repositories/task_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockTaskRepository extends Mock implements TaskRepository {}

class _MockProjectRepository extends Mock implements ProjectRepository {}

class _MockDashboardRepository extends Mock implements DashboardRepository {}

class _MockProfileRepository extends Mock implements ProfileRepository {}

void main() {
  late _MockTaskRepository taskRepo;
  late _MockProjectRepository projectRepo;
  late _MockDashboardRepository dashboardRepo;
  late _MockProfileRepository profileRepo;
  late GetDashboardSummary useCase;

  final refDate = DateTime(2026, 12, 10);

  TaskEntity makeTask(String id, String title, DateTime dueDate, String time) {
    return TaskEntity(
      id: id,
      title: title,
      description: '',
      projectId: null,
      priority: TaskPriority.high,
      status: TaskStatus.active,
      dueDate: dueDate,
      dueTime: time,
      reminderEnabled: true,
      reminderOffsetMinutes: 30,
      createdAt: refDate,
      updatedAt: refDate,
      subtasks: const [],
    );
  }

  setUp(() {
    taskRepo = _MockTaskRepository();
    projectRepo = _MockProjectRepository();
    dashboardRepo = _MockDashboardRepository();
    profileRepo = _MockProfileRepository();

    when(() => projectRepo.getAllProjects())
        .thenAnswer((_) async => const Success([]));
    when(() => profileRepo.getProfile()).thenAnswer(
      (_) async => const Success(
        UserProfile(
          displayName: 'Dara',
          hasCompletedOnboarding: true,
          languageCode: 'en',
        ),
      ),
    );

    useCase = GetDashboardSummary(
      taskRepo,
      projectRepo,
      dashboardRepo,
      profileRepo,
    );
  });

  test('marks notificationsRead=false when urgent tasks exist and signature differs', () async {
    final task = makeTask('t_1', 'Review PR', refDate, '14:00');
    when(() => taskRepo.getAllTasks()).thenAnswer((_) async => Success([task]));
    when(() => dashboardRepo.getAcknowledgedUpcomingSignature())
        .thenAnswer((_) async => const Success(null));

    final first = await useCase(
      GetDashboardSummaryParams(referenceDate: refDate),
    );
    expect(first.valueOrNull?.notificationsRead, isFalse);
    final sig = first.valueOrNull!.upcomingAlertSignature;
    expect(sig, isNotEmpty);

    // After acknowledging that exact signature, notificationsRead becomes true
    when(() => dashboardRepo.getAcknowledgedUpcomingSignature())
        .thenAnswer((_) async => Success(sig));
    final acknowledged = await useCase(
      GetDashboardSummaryParams(referenceDate: refDate),
    );
    expect(acknowledged.valueOrNull?.notificationsRead, isTrue);

    // Adding an earlier urgent task changes the signature -> re-triggers unread badge
    final earlierTask = makeTask('t_0', 'Morning standup', refDate, '09:00');
    when(() => taskRepo.getAllTasks())
        .thenAnswer((_) async => Success([task, earlierTask]));
    final retriggered = await useCase(
      GetDashboardSummaryParams(referenceDate: refDate),
    );
    expect(retriggered.valueOrNull?.notificationsRead, isFalse);
  });

  test(
    'shows only today tasks in Today and keeps tomorrow tasks upcoming',
    () async {
      final todayTask = makeTask('t_today', 'Today', refDate, '14:00');
      final tomorrowTask = makeTask(
        't_tomorrow',
        'Tomorrow',
        refDate.add(const Duration(days: 1)),
        '14:00',
      );
      when(() => taskRepo.getAllTasks())
          .thenAnswer((_) async => Success([todayTask, tomorrowTask]));
      when(() => dashboardRepo.getAcknowledgedUpcomingSignature())
          .thenAnswer((_) async => const Success(null));

      final result = await useCase(
        GetDashboardSummaryParams(referenceDate: refDate),
      );

      expect(result.valueOrNull?.todayTasks.map((task) => task.id), [
        't_today',
      ]);
      expect(result.valueOrNull?.upcomingDeadlines.map((task) => task.id), [
        't_tomorrow',
      ]);
    },
  );
}
