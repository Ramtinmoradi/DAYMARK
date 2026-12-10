import 'package:equatable/equatable.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../profile/domain/repositories/profile_repository.dart';
import '../../../projects/domain/repositories/project_repository.dart';
import '../../../tasks/domain/entities/task.dart';
import '../../../tasks/domain/repositories/task_repository.dart';
import '../entities/dashboard_summary.dart';
import '../repositories/dashboard_repository.dart';

class GetDashboardSummaryParams extends Equatable {
  const GetDashboardSummaryParams({this.referenceDate, this.tasks});

  final DateTime? referenceDate;
  final List<TaskEntity>? tasks;

  @override
  List<Object?> get props => [referenceDate, tasks];
}

class GetDashboardSummary
    implements UseCase<DashboardSummary, GetDashboardSummaryParams> {
  const GetDashboardSummary(
    this._taskRepository,
    this._projectRepository,
    this._dashboardRepository,
    this._profileRepository,
  );

  final TaskRepository _taskRepository;
  final ProjectRepository _projectRepository;
  final DashboardRepository _dashboardRepository;
  final ProfileRepository _profileRepository;

  @override
  Future<Result<DashboardSummary>> call(
    GetDashboardSummaryParams params,
  ) async {
    List<TaskEntity> tasks;
    if (params.tasks != null) {
      tasks = params.tasks!;
    } else {
      final tasksResult = await _taskRepository.getAllTasks();
      if (tasksResult.isFailure) {
        return ResultFailure(tasksResult.failureOrNull!);
      }
      tasks = tasksResult.valueOrNull ?? const [];
    }

    final projectsResult = await _projectRepository.getAllProjects();
    if (projectsResult.isFailure) {
      return ResultFailure(projectsResult.failureOrNull!);
    }

    final signatureResult = await _dashboardRepository
        .getAcknowledgedUpcomingSignature();
    final acknowledgedSignature = signatureResult.valueOrNull;

    final profileResult = await _profileRepository.getProfile();
    final displayName = profileResult.valueOrNull?.displayName;

    final today = DateTimeUtils.dateOnly(
      params.referenceDate ?? DateTime.now(),
    );
    final sevenDaysOut = DateTimeUtils.addDays(
      today,
      AppConstants.upcomingWindowDays,
    );

    final projects = projectsResult.valueOrNull ?? const [];
    final projectNamesById = {for (final p in projects) p.id: p.name};

    final todayTasks =
        tasks.where((t) => DateTimeUtils.isSameDay(t.dueDate, today)).toList()
          ..sort(
            (a, b) =>
                DateTimeUtils.to24Hour(a.dueTime)
                    .compareTo(DateTimeUtils.to24Hour(b.dueTime)),
          );

    final completedCount = todayTasks.where((t) => t.isCompleted).length;
    final totalCount = todayTasks.length;
    final progressPercent = totalCount > 0
        ? ((completedCount / totalCount) * 100).round()
        : 0;
    final remainingCount = totalCount - completedCount;

    final activeToday = todayTasks.where((t) => !t.isCompleted).toList();
    final nextActiveTask = activeToday.isNotEmpty ? activeToday.first : null;

    final upcomingDeadlines =
        tasks.where((t) {
          if (t.isCompleted) return false;
          final d = DateTimeUtils.dateOnly(t.dueDate);
          return d.isAfter(today) && !d.isAfter(sevenDaysOut);
        }).toList()..sort((a, b) {
          final keyA =
              '${DateTimeUtils.toIsoDate(a.dueDate)}T${DateTimeUtils.to24Hour(a.dueTime)}';
          final keyB =
              '${DateTimeUtils.toIsoDate(b.dueDate)}T${DateTimeUtils.to24Hour(b.dueTime)}';
          return keyA.compareTo(keyB);
        });

    final urgentList =
        tasks.where((t) {
          if (t.isCompleted) return false;
          return !DateTimeUtils.isBeforeDay(t.dueDate, today);
        }).toList()..sort((a, b) {
          final keyA =
              '${DateTimeUtils.toIsoDate(a.dueDate)}T${DateTimeUtils.to24Hour(a.dueTime)}';
          final keyB =
              '${DateTimeUtils.toIsoDate(b.dueDate)}T${DateTimeUtils.to24Hour(b.dueTime)}';
          return keyA.compareTo(keyB);
        });

    final topUrgent = urgentList.take(2).toList();
    final currentSignature = topUrgent
        .map(
          (t) =>
              '${t.id}:${DateTimeUtils.toIsoDate(t.dueDate)}:${t.dueTime}:${t.title}',
        )
        .join('|');

    final notificationsRead =
        topUrgent.isEmpty ||
        (acknowledgedSignature != null &&
            acknowledgedSignature == currentSignature);

    return Success(
      DashboardSummary(
        referenceDate: today,
        todayTasks: todayTasks,
        completedCount: completedCount,
        totalCount: totalCount,
        progressPercent: progressPercent,
        remainingCount: remainingCount,
        nextActiveTask: nextActiveTask,
        upcomingDeadlines: upcomingDeadlines,
        urgentNotifications: topUrgent,
        notificationsRead: notificationsRead,
        upcomingAlertSignature: currentSignature,
        projectNamesById: projectNamesById,
        displayName: displayName,
      ),
    );
  }
}
