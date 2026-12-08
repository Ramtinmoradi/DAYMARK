import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/constants/app_constants.dart';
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

  String _dateGroupLabel(TaskEntity task, DateTime today, DateTime tomorrow) {
    if (task.isOverdue(today)) return 'Overdue';
    if (DateTimeUtils.isSameDay(task.dueDate, today)) {
      return 'Today · ${DateTimeUtils.formatShortDate(task.dueDate)}';
    }
    if (DateTimeUtils.isSameDay(task.dueDate, tomorrow)) {
      return 'Tomorrow · ${DateTimeUtils.formatShortDate(task.dueDate)}';
    }
    return DateTimeUtils.formatWeekdayShortDate(task.dueDate);
  }

  Map<String, List<TaskEntity>> _groupTasks(
    List<TaskEntity> tasks,
    TaskSort sort,
  ) {
    final today = DateTimeUtils.today();
    final tomorrow = DateTimeUtils.addDays(today, 1);
    final groups = <String, List<TaskEntity>>{};

    for (final task in tasks) {
      final key = sort == TaskSort.priority
          ? '${task.priority.label} Priority'
          : _dateGroupLabel(task, today, tomorrow);
      groups.putIfAbsent(key, () => []).add(task);
    }
    return groups;
  }

  @override
  Widget build(BuildContext context) {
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
                          hint: 'Search title, project, date, or priority...',
                          leadingIcon: Icons.search_rounded,
                          fillColor: AppColors.surface,
                          borderRadius: AppRadius.lgAll,
                          trailingAction: state.searchQuery.isNotEmpty
                              ? IconButton(
                                  onPressed: () {
                                    _searchController.clear();
                                    context
                                        .read<TaskListBloc>()
                                        .add(const TaskListSearchChanged(''));
                                  },
                                  tooltip: 'Clear search',
                                  icon: const Icon(
                                    Icons.close_rounded,
                                    size: 16,
                                    color: AppColors.onSurfaceVariant,
                                  ),
                                )
                              : null,
                          onChanged: (value) {
                            context
                                .read<TaskListBloc>()
                                .add(TaskListSearchChanged(value));
                          },
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              AppFilterChip(
                                label: 'All (${state.allTasksCount})',
                                isSelected: state.filter == TaskFilter.all,
                                onSelected: () => context
                                    .read<TaskListBloc>()
                                    .add(const TaskListFilterChanged(
                                      TaskFilter.all,
                                    )),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              AppFilterChip(
                                label: 'Upcoming (${state.upcomingCount})',
                                isSelected: state.filter == TaskFilter.upcoming,
                                onSelected: () => context
                                    .read<TaskListBloc>()
                                    .add(const TaskListFilterChanged(
                                      TaskFilter.upcoming,
                                    )),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              AppFilterChip(
                                label: 'Completed (${state.completedCount})',
                                isSelected:
                                    state.filter == TaskFilter.completed,
                                onSelected: () => context
                                    .read<TaskListBloc>()
                                    .add(const TaskListFilterChanged(
                                      TaskFilter.completed,
                                    )),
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
    final subtitle = state is TaskListLoaded
        ? '${state.activeCount} active · ${state.completedCount} completed'
        : 'Loading tasks...';
    final sortLabel =
        state is TaskListLoaded ? state.sort.label : TaskSort.dueDate.label;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('All Tasks', style: AppTypography.displayLgMobile),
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
                onTap: () => context
                    .read<TaskListBloc>()
                    .add(const TaskListSortToggled()),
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
              semanticLabel: 'Create new task',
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
    final String title;
    final String message;
    if (state.searchQuery.isNotEmpty) {
      title = 'No tasks match "${state.searchQuery}"';
      message = 'Try another keyword or clear the search bar.';
    } else if (state.filter == TaskFilter.upcoming) {
      title = 'No upcoming tasks';
      message = 'All scheduled tasks are completed or in the past.';
    } else if (state.filter == TaskFilter.completed) {
      title = 'No completed tasks yet';
      message = 'Check off a task to see it archived here.';
    } else {
      title = 'No tasks yet';
      message = 'Create your first task to get started.';
    }

    return AppEmptyState(
      icon: Icons.filter_list_off_rounded,
      title: title,
      message: message,
      actionLabel: 'Clear filters',
      onAction: () {
        _searchController.clear();
        context.read<TaskListBloc>().add(const TaskListFiltersReset());
      },
    );
  }

  List<Widget> _buildGroupedSections(
    BuildContext context,
    TaskListLoaded state,
  ) {
    final grouped = _groupTasks(state.tasks, state.sort);
    final widgets = <Widget>[];

    for (final entry in grouped.entries) {
      final groupTitle = entry.key;
      final items = entry.value;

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
                      color: groupTitle == 'Overdue'
                          ? AppColors.error
                          : AppColors.deepNavy,
                    ),
                  ),
                  Text(
                    '${items.length} ${items.length == 1 ? 'task' : 'tasks'}',
                    style: AppTypography.monoSm,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              ...items.map((task) {
                final projectName = task.projectId != null
                    ? (state.projectNamesById[task.projectId!] ??
                        AppConstants.unassignedProjectLabel)
                    : AppConstants.unassignedProjectLabel;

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
                        context
                            .read<TaskListBloc>()
                            .add(const TaskListLoadedEvent());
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
