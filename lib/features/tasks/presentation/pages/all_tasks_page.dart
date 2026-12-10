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
import '../../../../core/design_system/widgets/indicators/app_filter_chip.dart';
import '../../../../core/design_system/widgets/inputs/app_text_field.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../../shared/extensions/context_extensions.dart';
import '../../domain/entities/task.dart';
import '../../domain/enums/task_filter.dart';
import '../../domain/enums/task_priority.dart';
import '../../domain/enums/task_sort.dart';
import '../bloc/task_list/task_list_bloc.dart';
import '../bloc/task_list/task_list_event.dart';
import '../bloc/task_list/task_list_state.dart';
import '../widgets/task_card.dart';

class AllTasksPage extends StatefulWidget {
  const AllTasksPage({super.key});

  @override
  State<AllTasksPage> createState() => _AllTasksPageState();
}

class _AllTasksPageState extends State<AllTasksPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _dateGroupLabel(
    BuildContext context,
    TaskEntity task,
    DateTime today,
    DateTime tomorrow,
  ) {
    final l10n = context.l10n;
    final locale = context.localeCode;
    if (task.isOverdue(today)) return l10n.overdueGroup;
    if (DateTimeUtils.isSameDay(task.dueDate, today)) {
      return l10n.todayGroup(
        DateTimeUtils.formatShortDate(task.dueDate, locale),
      );
    }
    if (DateTimeUtils.isSameDay(task.dueDate, tomorrow)) {
      return l10n.tomorrowGroup(
        DateTimeUtils.formatShortDate(task.dueDate, locale),
      );
    }
    return DateTimeUtils.formatWeekdayShortDate(task.dueDate, locale);
  }

  String _priorityGroupLabel(BuildContext context, TaskPriority priority) {
    final l10n = context.l10n;
    final pLabel = switch (priority) {
      TaskPriority.high => l10n.priorityHigh,
      TaskPriority.medium => l10n.priorityMedium,
      TaskPriority.low => l10n.priorityLow,
    };
    return l10n.priorityGroup(pLabel);
  }

  Map<String, ({bool isOverdue, List<TaskEntity> tasks})> _groupTasks(
    BuildContext context,
    List<TaskEntity> tasks,
    TaskSort sort,
  ) {
    final today = DateTimeUtils.today();
    final tomorrow = DateTimeUtils.addDays(today, 1);
    final groups = <String, ({bool isOverdue, List<TaskEntity> tasks})>{};

    for (final task in tasks) {
      final isOverdueGroup = sort != TaskSort.priority && task.isOverdue(today);
      final key = sort == TaskSort.priority
          ? _priorityGroupLabel(context, task.priority)
          : _dateGroupLabel(context, task, today, tomorrow);
      final existing = groups[key];
      if (existing == null) {
        groups[key] = (isOverdue: isOverdueGroup, tasks: [task]);
      } else {
        existing.tasks.add(task);
      }
    }
    return groups;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = context.localeCode;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: BlocConsumer<TaskListBloc, TaskListState>(
          listener: (context, state) {
            if (state is TaskListLoaded && state.operationError != null) {
              context.showDaymarkToast(state.operationError!, isError: true);
            }
          },
          builder: (context, state) {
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
                    child: _buildHeader(context, state),
                  ),
                ),
                if (state is TaskListError)
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xl,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: StorageErrorBanner(message: state.message),
                    ),
                  )
                else if (state is TaskListLoading || state is TaskListInitial)
                  const SliverFillRemaining(
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primaryNavy,
                      ),
                    ),
                  )
                else if (state is TaskListLoaded)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.xl,
                      AppSpacing.sm,
                      AppSpacing.xl,
                      AppDimensions.bottomScrollClearance,
                    ),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        AppTextField(
                          controller: _searchController,
                          hint: l10n.searchTasksHint,
                          leadingIcon: Icons.search_rounded,
                          fillColor: AppColors.surface,
                          borderRadius: AppRadius.lgAll,
                          trailingAction: state.searchQuery.isNotEmpty
                              ? IconButton(
                                  onPressed: () {
                                    _searchController.clear();
                                    context.read<TaskListBloc>().add(
                                      const TaskListSearchChanged(''),
                                    );
                                  },
                                  tooltip: l10n.clearSearchSemantic,
                                  icon: const Icon(
                                    Icons.close_rounded,
                                    size: 16,
                                    color: AppColors.onSurfaceVariant,
                                  ),
                                )
                              : null,
                          onChanged: (value) {
                            context.read<TaskListBloc>().add(
                              TaskListSearchChanged(value),
                            );
                          },
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              AppFilterChip(
                                label: l10n.filterAllCount(
                                  DateTimeUtils.formatInt(
                                    state.allTasksCount,
                                    locale,
                                  ),
                                ),
                                isSelected: state.filter == TaskFilter.all,
                                onSelected: () =>
                                    context.read<TaskListBloc>().add(
                                      const TaskListFilterChanged(
                                        TaskFilter.all,
                                      ),
                                    ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              AppFilterChip(
                                label: l10n.filterUpcomingCount(
                                  DateTimeUtils.formatInt(
                                    state.upcomingCount,
                                    locale,
                                  ),
                                ),
                                isSelected: state.filter == TaskFilter.upcoming,
                                onSelected: () =>
                                    context.read<TaskListBloc>().add(
                                      const TaskListFilterChanged(
                                        TaskFilter.upcoming,
                                      ),
                                    ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              AppFilterChip(
                                label: l10n.filterCompletedCount(
                                  DateTimeUtils.formatInt(
                                    state.completedCount,
                                    locale,
                                  ),
                                ),
                                isSelected:
                                    state.filter == TaskFilter.completed,
                                onSelected: () =>
                                    context.read<TaskListBloc>().add(
                                      const TaskListFilterChanged(
                                        TaskFilter.completed,
                                      ),
                                    ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        if (state.isEmpty)
                          _buildEmptyState(context, state)
                        else
                          ..._buildGroupedSections(context, state),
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

  Widget _buildHeader(BuildContext context, TaskListState state) {
    final l10n = context.l10n;
    final locale = context.localeCode;
    final subtitle = state is TaskListLoaded
        ? l10n.activeCompletedSubtitle(
            DateTimeUtils.formatInt(state.activeCount, locale),
            DateTimeUtils.formatInt(state.completedCount, locale),
          )
        : l10n.loadingTasks;
    final sortLabel = state is TaskListLoaded
        ? (state.sort == TaskSort.priority
              ? l10n.sortPriority
              : l10n.sortDueDate)
        : l10n.sortDueDate;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.allTasksTitle, style: AppTypography.displayLgMobile),
              const SizedBox(height: AppSpacing.xs),
              Text(
                subtitle,
                style: AppTypography.bodySm.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
        Row(
          children: [
            Material(
              color: AppColors.surface,
              shape: const StadiumBorder(
                side: BorderSide(color: AppColors.border),
              ),
              child: InkWell(
                onTap: () => context.read<TaskListBloc>().add(
                  const TaskListSortToggled(),
                ),
                customBorder: const StadiumBorder(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.swap_vert_rounded,
                        size: 16,
                        color: AppColors.primaryNavy,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        sortLabel,
                        style: AppTypography.labelMd.copyWith(
                          color: AppColors.primaryNavy,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            AppIconButton(
              icon: Icons.add_rounded,
              semanticLabel: l10n.createNewTaskSemantic,
              onPressed: () async {
                await context.push(
                  RoutePaths.createTaskLocation(returnTo: RoutePaths.tasks),
                );
                if (context.mounted) {
                  context.read<TaskListBloc>().add(const TaskListLoadedEvent());
                }
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context, TaskListLoaded state) {
    final l10n = context.l10n;
    final String title;
    final String message;
    if (state.searchQuery.isNotEmpty) {
      title = l10n.noTasksMatchQuery(state.searchQuery);
      message = l10n.tryAnotherKeyword;
    } else if (state.filter == TaskFilter.upcoming) {
      title = l10n.noUpcomingTasksTitle;
      message = l10n.noUpcomingTasksDesc;
    } else if (state.filter == TaskFilter.completed) {
      title = l10n.noCompletedTasksTitle;
      message = l10n.noCompletedTasksDesc;
    } else {
      title = l10n.noTasksYetTitle;
      message = l10n.noTasksYetDesc;
    }

    final noTasksAtAll = state.allTasksCount == 0;
    return AppEmptyState(
      icon: noTasksAtAll
          ? Icons.checklist_rounded
          : Icons.filter_list_off_rounded,
      title: title,
      message: message,
      actionLabel: noTasksAtAll ? l10n.createTask : l10n.clearFilters,
      onAction: noTasksAtAll
          ? () async {
              await context.push(
                RoutePaths.createTaskLocation(returnTo: RoutePaths.tasks),
              );
              if (context.mounted) {
                context.read<TaskListBloc>().add(const TaskListLoadedEvent());
              }
            }
          : () {
              _searchController.clear();
              context.read<TaskListBloc>().add(const TaskListFiltersReset());
            },
    );
  }

  List<Widget> _buildGroupedSections(
    BuildContext context,
    TaskListLoaded state,
  ) {
    final l10n = context.l10n;
    final grouped = _groupTasks(context, state.tasks, state.sort);
    final widgets = <Widget>[];

    for (final entry in grouped.entries) {
      final groupTitle = entry.key;
      final groupData = entry.value;
      final items = groupData.tasks;

      widgets.add(
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    groupTitle,
                    style: AppTypography.titleMd.copyWith(
                      fontFamily: AppTypography.headingFamily,
                      fontWeight: FontWeight.w700,
                      color: groupData.isOverdue
                          ? AppColors.error
                          : AppColors.deepNavy,
                    ),
                  ),
                  Text(
                    l10n.taskCountLabel(items.length),
                    style: AppTypography.monoSm,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              ...items.map((task) {
                final projectName = task.projectId != null
                    ? (state.projectNamesById[task.projectId!] ??
                          l10n.unassignedLabel)
                    : l10n.unassignedLabel;

                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: TaskCard(
                    task: task,
                    projectName: projectName,
                    showDateWithTime: true,
                    onToggle: (isDone) {
                      context.read<TaskListBloc>().add(
                        TaskListCompletionToggled(
                          taskId: task.id,
                          isCompleted: isDone,
                        ),
                      );
                    },
                    onTap: () async {
                      await context.push(
                        RoutePaths.taskDetailsLocation(
                          task.id,
                          returnTo: RoutePaths.tasks,
                        ),
                      );
                      if (context.mounted) {
                        context.read<TaskListBloc>().add(
                          const TaskListLoadedEvent(),
                        );
                      }
                    },
                  ),
                );
              }),
            ],
          ),
        ),
      );
    }

    return widgets;
  }
}
