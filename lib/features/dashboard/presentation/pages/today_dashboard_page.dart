import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/design_system/theme/app_colors.dart';
import '../../../../core/design_system/theme/app_typography.dart';
import '../../../../core/design_system/tokens/app_dimensions.dart';
import '../../../../core/design_system/tokens/app_radius.dart';
import '../../../../core/design_system/tokens/app_spacing.dart';
import '../../../../core/design_system/widgets/buttons/app_icon_button.dart';
import '../../../../core/design_system/widgets/common/app_empty_state.dart';
import '../../../../core/design_system/widgets/common/storage_error_banner.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../../shared/extensions/context_extensions.dart';
import '../../../tasks/presentation/widgets/task_card.dart';
import '../bloc/dashboard_bloc.dart';
import '../bloc/dashboard_event.dart';
import '../bloc/dashboard_state.dart';
import '../widgets/app_fab.dart';
import '../widgets/notifications_popover.dart';
import '../widgets/productivity_summary_card.dart';
import '../widgets/upcoming_deadline_tile.dart';

class TodayDashboardPage extends StatefulWidget {
  const TodayDashboardPage({super.key});

  @override
  State<TodayDashboardPage> createState() => _TodayDashboardPageState();
}

class _TodayDashboardPageState extends State<TodayDashboardPage> {
  bool _showNotifications = false;

  Future<void> _openCreateTask(BuildContext context) async {
    await context.push(
      RoutePaths.createTaskLocation(returnTo: RoutePaths.today),
    );
    if (context.mounted) {
      context.read<DashboardBloc>().add(const DashboardLoadedEvent());
    }
  }

  Future<void> _openTaskDetails(BuildContext context, String taskId) async {
    await context.push(
      RoutePaths.taskDetailsLocation(taskId, returnTo: RoutePaths.today),
    );
    if (context.mounted) {
      context.read<DashboardBloc>().add(const DashboardLoadedEvent());
    }
  }

  Future<void> _openProfile(BuildContext context) async {
    await context.push(RoutePaths.profile);
    if (context.mounted) {
      context.read<DashboardBloc>().add(const DashboardLoadedEvent());
    }
  }

  String _greetingText(BuildContext context, DashboardState state) {
    final l10n = context.l10n;
    if (state is DashboardLoaded) {
      final name = state.summary.displayName?.trim();
      if (name != null && name.isNotEmpty) {
        return l10n.greetingMorning(name);
      }
    }
    return l10n.welcomeTitle;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = context.localeCode;
    final today = DateTimeUtils.today();

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: AppFab(onPressed: () => _openCreateTask(context)),
      body: SafeArea(
        bottom: false,
        child: BlocConsumer<DashboardBloc, DashboardState>(
          listener: (context, state) {
            if (state is DashboardLoaded && state.operationError != null) {
              context.showDaymarkToast(state.operationError!, isError: true);
            }
          },
          builder: (context, state) {
            final showDot =
                state is DashboardLoaded &&
                !state.summary.notificationsRead &&
                state.summary.urgentNotifications.isNotEmpty;

            return Stack(
              children: [
                CustomScrollView(
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.xl,
                        AppSpacing.xxl,
                        AppSpacing.xl,
                        AppSpacing.md,
                      ),
                      sliver: SliverToBoxAdapter(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Semantics(
                                button: true,
                                label: l10n.openProfileSemantic,
                                child: InkWell(
                                  onTap: () => _openProfile(context),
                                  borderRadius: AppRadius.defaultAll,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: AppSpacing.xs,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          DateTimeUtils.formatHeaderDate(
                                            today,
                                            locale,
                                          ).toUpperCase(),
                                          style: AppTypography.labelMd.copyWith(
                                            color: AppColors.onSurfaceVariant,
                                            letterSpacing: locale == 'fa'
                                                ? 0
                                                : 0.8,
                                          ),
                                        ),
                                        const SizedBox(height: AppSpacing.xs),
                                        Text(
                                          _greetingText(context, state),
                                          style: AppTypography.displayLgMobile,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                AppIconButton(
                                  icon: Icons.person_outline_rounded,
                                  semanticLabel: l10n.profileSemantic,
                                  onPressed: () => _openProfile(context),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                AppIconButton(
                                  icon: Icons.notifications_outlined,
                                  semanticLabel: l10n.notificationsSemantic,
                                  showBadgeDot: showDot,
                                  onPressed: () {
                                    setState(() {
                                      _showNotifications = !_showNotifications;
                                    });
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (state is DashboardError)
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xl,
                        ),
                        sliver: SliverToBoxAdapter(
                          child: StorageErrorBanner(message: state.message),
                        ),
                      )
                    else if (state is DashboardLoading ||
                        state is DashboardInitial)
                      const SliverFillRemaining(
                        child: Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primaryNavy,
                          ),
                        ),
                      )
                    else if (state is DashboardLoaded)
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.xl,
                          AppSpacing.sm,
                          AppSpacing.xl,
                          AppDimensions.bottomScrollClearance,
                        ),
                        sliver: SliverList(
                          delegate: SliverChildListDelegate([
                            ProductivitySummaryCard(
                              completedCount: state.summary.completedCount,
                              totalCount: state.summary.totalCount,
                              progressPercent: state.summary.progressPercent,
                              remainingCount: state.summary.remainingCount,
                              nextTaskTime:
                                  state.summary.nextActiveTask?.dueTime,
                            ),
                            if (state.summary.isAllTodayComplete) ...[
                              const SizedBox(height: AppSpacing.xxl),
                              _buildCompletedDayBanner(context),
                            ],
                            const SizedBox(height: AppSpacing.xxl),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  l10n.todaysTasks,
                                  style: AppTypography.titleLg,
                                ),
                                GestureDetector(
                                  onTap: () => context.go(RoutePaths.tasks),
                                  child: Text(
                                    l10n.seeAll,
                                    style: AppTypography.labelMd.copyWith(
                                      color: AppColors.primaryNavy,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.md),
                            if (state.summary.todayTasks.isEmpty)
                              AppEmptyState(
                                icon: Icons.event_available_outlined,
                                title: l10n.noTasksTodayTitle,
                                message: l10n.noTasksTodayMessage,
                                actionLabel: l10n.createTask,
                                onAction: () => _openCreateTask(context),
                              )
                            else
                              ...state.summary.todayTasks.map((task) {
                                final projectName = task.projectId != null
                                    ? (state.summary.projectNamesById[task
                                              .projectId!] ??
                                          l10n.unassignedLabel)
                                    : l10n.unassignedLabel;
                                return Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: AppSpacing.md,
                                  ),
                                  child: TaskCard(
                                    task: task,
                                    projectName: projectName,
                                    onToggle: (isDone) {
                                      context.read<DashboardBloc>().add(
                                        DashboardTaskToggled(
                                          taskId: task.id,
                                          isCompleted: isDone,
                                        ),
                                      );
                                    },
                                    onTap: () =>
                                        _openTaskDetails(context, task.id),
                                  ),
                                );
                              }),
                            const SizedBox(height: AppSpacing.xl),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  l10n.upcomingDeadlines,
                                  style: AppTypography.titleLg,
                                ),
                                Text(
                                  l10n.next7Days,
                                  style: AppTypography.labelMd.copyWith(
                                    color: AppColors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.md),
                            if (state.summary.upcomingDeadlines.isEmpty)
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(AppSpacing.lg),
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: AppRadius.lgAll,
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: Text(
                                  l10n.noUpcomingDeadlines,
                                  textAlign: TextAlign.center,
                                  style: AppTypography.bodySm,
                                ),
                              )
                            else
                              ...state.summary.upcomingDeadlines.map((task) {
                                final projectName = task.projectId != null
                                    ? (state.summary.projectNamesById[task
                                              .projectId!] ??
                                          l10n.unassignedLabel)
                                    : l10n.unassignedLabel;
                                return Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: AppSpacing.md,
                                  ),
                                  child: UpcomingDeadlineTile(
                                    task: task,
                                    projectName: projectName,
                                    onTap: () =>
                                        _openTaskDetails(context, task.id),
                                  ),
                                );
                              }),
                          ]),
                        ),
                      ),
                  ],
                ),
                if (_showNotifications && state is DashboardLoaded)
                  Positioned.fill(
                    child: GestureDetector(
                      onTap: () => setState(() => _showNotifications = false),
                      behavior: HitTestBehavior.translucent,
                      child: Stack(
                        children: [
                          PositionedDirectional(
                            top: 84,
                            end: AppSpacing.xl,
                            child: GestureDetector(
                              onTap: () {},
                              child: NotificationsPopover(
                                urgentTasks: state.summary.urgentNotifications,
                                referenceDate: state.summary.referenceDate,
                                onMarkAllRead: () {
                                  setState(() => _showNotifications = false);
                                  context.read<DashboardBloc>().add(
                                    const DashboardNotificationsMarkedRead(),
                                  );
                                },
                                onSelectTask: (task) {
                                  setState(() => _showNotifications = false);
                                  _openTaskDetails(context, task.id);
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildCompletedDayBanner(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.successBg,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.task_alt_rounded,
            size: 22,
            color: AppColors.success,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.allTodayCompleteTitle,
                  style: AppTypography.titleMd.copyWith(
                    color: AppColors.success,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.allTodayCompleteSubtitle,
                  style: AppTypography.bodySm.copyWith(
                    color: AppColors.mainText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
