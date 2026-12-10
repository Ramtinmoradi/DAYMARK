import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/design_system/theme/app_colors.dart';
import '../../../../core/design_system/theme/app_typography.dart';
import '../../../../core/design_system/tokens/app_dimensions.dart';
import '../../../../core/design_system/tokens/app_radius.dart';
import '../../../../core/design_system/tokens/app_spacing.dart';
import '../../../../core/design_system/widgets/common/app_empty_state.dart';
import '../../../../core/design_system/widgets/common/storage_error_banner.dart';
import '../../../../core/design_system/widgets/indicators/priority_badge.dart';
import '../../../../core/design_system/widgets/indicators/status_badge.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../../shared/extensions/context_extensions.dart';
import '../../../tasks/domain/entities/task.dart';
import '../../../tasks/domain/enums/task_priority.dart';
import '../bloc/calendar_bloc.dart';
import '../bloc/calendar_event.dart';
import '../bloc/calendar_state.dart';
import '../widgets/calendar_header.dart';
import '../widgets/calendar_month_grid.dart';

class CalendarPage extends StatelessWidget {
  const CalendarPage({super.key});

  Future<void> _openCreateForDate(
    BuildContext context,
    DateTime selectedDate,
  ) async {
    await context.push(
      RoutePaths.createTaskLocation(
        returnTo: RoutePaths.calendar,
        initialDateIso: DateTimeUtils.toIsoDate(selectedDate),
      ),
    );
    if (context.mounted) {
      context.read<CalendarBloc>().add(
        CalendarInitialized(initialDate: selectedDate),
      );
    }
  }

  Future<void> _openTaskDetails(
    BuildContext context,
    String taskId,
    DateTime selectedDate,
  ) async {
    await context.push(
      RoutePaths.taskDetailsLocation(taskId, returnTo: RoutePaths.calendar),
    );
    if (context.mounted) {
      context.read<CalendarBloc>().add(
        CalendarInitialized(initialDate: selectedDate),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = context.localeCode;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: BlocBuilder<CalendarBloc, CalendarState>(
          builder: (context, state) {
            if (state is CalendarError) {
              return Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: StorageErrorBanner(message: state.message),
              );
            }

            if (state is CalendarLoading || state is CalendarInitial) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.primaryNavy),
              );
            }

            if (state is! CalendarLoaded) {
              return const SizedBox.shrink();
            }

            final data = state.data;
            final dayTasks = data.selectedDateTasks;

            return CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xl,
                    AppSpacing.xxl,
                    AppSpacing.xl,
                    AppSpacing.md,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: CalendarHeader(
                      year: data.year,
                      month: data.month,
                      onTodayTap: () => context.read<CalendarBloc>().add(
                        const CalendarTodayRequested(),
                      ),
                      onPreviousMonth: () => context.read<CalendarBloc>().add(
                        const CalendarPreviousMonthRequested(),
                      ),
                      onNextMonth: () => context.read<CalendarBloc>().add(
                        const CalendarNextMonthRequested(),
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xl,
                    AppSpacing.sm,
                    AppSpacing.xl,
                    AppDimensions.bottomScrollClearance,
                  ),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      CalendarMonthGrid(
                        year: data.year,
                        month: data.month,
                        selectedDate: data.selectedDate,
                        tasksByDateKey: data.tasksByDateKey,
                        onDateSelected: (date) => context
                            .read<CalendarBloc>()
                            .add(CalendarDateSelected(date)),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            DateTimeUtils.formatHeaderDate(
                              data.selectedDate,
                              locale,
                            ),
                            style: AppTypography.titleLg,
                          ),
                          Text(
                            l10n.scheduledCount(
                              DateTimeUtils.formatInt(dayTasks.length, locale),
                            ),
                            style: AppTypography.monoSm,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      if (dayTasks.isEmpty)
                        AppEmptyState(
                          compact: true,
                          icon: Icons.event_busy_outlined,
                          title: l10n.noTasksScheduledFor(
                            DateTimeUtils.formatShortDate(
                              data.selectedDate,
                              locale,
                            ),
                          ),
                          message: l10n.noTasksScheduledDesc,
                          actionLabel: l10n.scheduleTaskAction,
                          onAction: () =>
                              _openCreateForDate(context, data.selectedDate),
                        )
                      else
                        ...dayTasks.map((task) {
                          final projectName = task.projectId != null
                              ? (data.projectNamesById[task.projectId!] ??
                                    l10n.unassignedLabel)
                              : l10n.unassignedLabel;
                          return Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.md,
                            ),
                            child: _CalendarTaskTile(
                              task: task,
                              projectName: projectName,
                              onTap: () => _openTaskDetails(
                                context,
                                task.id,
                                data.selectedDate,
                              ),
                            ),
                          );
                        }),
                    ]),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CalendarTaskTile extends StatelessWidget {
  const _CalendarTaskTile({
    required this.task,
    required this.projectName,
    required this.onTap,
  });

  final TaskEntity task;
  final String projectName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final locale = context.localeCode;
    final isDone = task.isCompleted;
    final timeColor = (!isDone && task.priority == TaskPriority.high)
        ? AppColors.onSoftOrange
        : AppColors.primaryNavy;

    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.lgAll,
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.lgAll,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: [
              Text(
                DateTimeUtils.formatDisplayTime(task.dueTime, locale),
                style: AppTypography.monoSm.copyWith(color: timeColor),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: AppTypography.titleMd.copyWith(
                        color: isDone
                            ? AppColors.onSurfaceVariant
                            : AppColors.mainText,
                        decoration: isDone
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(projectName, style: AppTypography.bodySm),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              if (isDone)
                const StatusBadge(type: StatusBadgeType.completed)
              else
                PriorityBadge(
                  level: switch (task.priority) {
                    TaskPriority.high => PriorityBadgeLevel.high,
                    TaskPriority.medium => PriorityBadgeLevel.medium,
                    TaskPriority.low => PriorityBadgeLevel.low,
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
