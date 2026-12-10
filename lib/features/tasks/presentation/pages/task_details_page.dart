import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/router/route_names.dart';
import '../../../../core/design_system/theme/app_colors.dart';
import '../../../../core/design_system/theme/app_typography.dart';
import '../../../../core/design_system/tokens/app_dimensions.dart';
import '../../../../core/design_system/tokens/app_radius.dart';
import '../../../../core/design_system/tokens/app_spacing.dart';
import '../../../../core/design_system/widgets/buttons/app_button.dart';
import '../../../../core/design_system/widgets/buttons/app_icon_button.dart';
import '../../../../core/design_system/widgets/common/app_empty_state.dart';
import '../../../../core/design_system/widgets/common/storage_error_banner.dart';
import '../../../../core/design_system/widgets/dialogs/app_confirm_dialog.dart';
import '../../../../core/design_system/widgets/indicators/priority_badge.dart';
import '../../../../core/design_system/widgets/indicators/project_progress.dart';
import '../../../../core/design_system/widgets/indicators/status_badge.dart';
import '../../../../core/design_system/widgets/inputs/app_text_field.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../../shared/extensions/context_extensions.dart';
import '../../../reminders/domain/entities/reminder_schedule_result.dart';
import '../../../reminders/domain/usecases/open_reminder_settings.dart';
import '../../domain/enums/task_priority.dart';
import '../bloc/task_detail/task_detail_bloc.dart';
import '../bloc/task_detail/task_detail_event.dart';
import '../bloc/task_detail/task_detail_state.dart';
import '../widgets/edit_task_sheet.dart';
import '../widgets/subtask_checklist_item.dart';
import '../widgets/task_metadata_grid.dart';

class TaskDetailsPage extends StatefulWidget {
  const TaskDetailsPage({required this.taskId, this.returnTo, super.key});

  final String taskId;
  final String? returnTo;

  @override
  State<TaskDetailsPage> createState() => _TaskDetailsPageState();
}

class _TaskDetailsPageState extends State<TaskDetailsPage> {
  final TextEditingController _subtaskController = TextEditingController();

  @override
  void dispose() {
    _subtaskController.dispose();
    super.dispose();
  }

  void _navigateBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else if (widget.returnTo != null && widget.returnTo!.isNotEmpty) {
      context.go(widget.returnTo!);
    } else {
      context.go(RoutePaths.today);
    }
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final l10n = context.l10n;
    final confirmed = await AppConfirmDialog.show(
      context,
      title: l10n.deleteTaskConfirmTitle,
      message: l10n.deleteTaskConfirmMessage,
      confirmLabel: l10n.deleteTask,
    );
    if (confirmed == true && context.mounted) {
      context.read<TaskDetailBloc>().add(const TaskDetailDeleted());
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TaskDetailBloc, TaskDetailState>(
      listener: (context, state) {
        if (state is TaskDetailDeletedSuccess) {
          if (state.reminderFailureMessage != null) {
            context.showDaymarkToast(
              state.reminderFailureMessage!,
              isError: true,
            );
          }
          _navigateBack(context);
        } else if (state is TaskDetailLoaded) {
          final l10n = context.l10n;
          if (state.isErrorStatus && state.statusMessage != null) {
            context.showDaymarkToast(state.statusMessage!, isError: true);
          } else if (state.reminderScheduleStatus ==
              ReminderScheduleStatus.permissionDenied) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(l10n.reminderPermissionDeniedBanner),
                action: SnackBarAction(
                  label: l10n.reminderOpenSettings,
                  onPressed: () {
                    getIt<OpenReminderSettings>()(const NoParams());
                  },
                ),
              ),
            );
          } else if (state.reminderScheduleStatus ==
              ReminderScheduleStatus.skippedPast) {
            context.showDaymarkToast(l10n.reminderSkippedPastBanner);
          } else if (state.statusCode != null) {
            final msg = switch (state.statusCode!) {
              TaskDetailStatusCode.taskMarkedComplete =>
                l10n.taskMarkedComplete,
              TaskDetailStatusCode.taskRestoredActive =>
                l10n.taskRestoredActive,
              TaskDetailStatusCode.taskUpdated => l10n.taskUpdated,
              TaskDetailStatusCode.taskDuplicated => l10n.taskDuplicated,
              TaskDetailStatusCode.subtaskAdded => l10n.subtaskAdded,
            };
            context.showDaymarkToast(msg);
          }
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                _buildHeader(context, state),
                Expanded(child: _buildBody(context, state)),
              ],
            ),
          ),
          bottomNavigationBar: state is TaskDetailLoaded
              ? _buildBottomAction(context, state)
              : null,
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, TaskDetailState state) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.xxl,
        AppSpacing.xl,
        AppSpacing.md,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          AppIconButton(
            icon: Icons.arrow_back_rounded,
            semanticLabel: l10n.goBackSemantic,
            onPressed: () => _navigateBack(context),
          ),
          Text(l10n.taskDetailsTitle, style: AppTypography.titleLg),
          if (state is TaskDetailLoaded)
            PopupMenuButton<String>(
              tooltip: l10n.moreOptionsTooltip,
              color: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: AppRadius.lgAll,
                side: const BorderSide(color: AppColors.border),
              ),
              onSelected: (value) {
                switch (value) {
                  case 'edit':
                    EditTaskSheet.show(
                      context,
                      task: state.task,
                      projects: state.projects,
                      onSave: (updated) {
                        context.read<TaskDetailBloc>().add(
                          TaskDetailUpdated(updated),
                        );
                      },
                    );
                  case 'duplicate':
                    context.read<TaskDetailBloc>().add(
                      const TaskDetailDuplicated(),
                    );
                  case 'delete':
                    _confirmDelete(context);
                }
              },
              itemBuilder: (_) => [
                PopupMenuItem<String>(
                  value: 'edit',
                  child: Row(
                    children: [
                      const Icon(
                        Icons.edit_outlined,
                        size: 18,
                        color: AppColors.primaryNavy,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(l10n.editTask, style: AppTypography.labelMd),
                    ],
                  ),
                ),
                PopupMenuItem<String>(
                  value: 'duplicate',
                  child: Row(
                    children: [
                      const Icon(
                        Icons.content_copy_outlined,
                        size: 18,
                        color: AppColors.primaryNavy,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(l10n.duplicateTask, style: AppTypography.labelMd),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                PopupMenuItem<String>(
                  value: 'delete',
                  child: Row(
                    children: [
                      const Icon(
                        Icons.delete_outline,
                        size: 18,
                        color: AppColors.error,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        l10n.deleteTask,
                        style: AppTypography.labelMd.copyWith(
                          color: AppColors.error,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              child: Container(
                width: AppDimensions.iconButtonSize,
                height: AppDimensions.iconButtonSize,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.border),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.more_horiz_rounded,
                  size: 20,
                  color: AppColors.primaryNavy,
                ),
              ),
            )
          else
            const SizedBox(width: AppDimensions.iconButtonSize),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, TaskDetailState state) {
    final l10n = context.l10n;
    final locale = context.localeCode;

    if (state is TaskDetailLoading || state is TaskDetailInitial) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primaryNavy),
      );
    }

    if (state is TaskDetailNotFound) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: AppEmptyState(
            icon: Icons.search_off_rounded,
            title: l10n.taskNotFoundTitle,
            message: l10n.taskNotFoundMessage,
            actionLabel: l10n.returnToAllTasks,
            onAction: () => context.go(RoutePaths.tasks),
          ),
        ),
      );
    }

    if (state is TaskDetailError) {
      return Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: StorageErrorBanner(message: state.message),
      );
    }

    if (state is! TaskDetailLoaded) {
      return const SizedBox.shrink();
    }

    final task = state.task;
    final isDone = task.isCompleted;
    final subtasks = task.subtasks;
    final subPct = (task.subtaskProgress * 100).round();
    final projectLabel = task.projectId == null
        ? l10n.unassignedLabel
        : state.projectName;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.sm,
        AppSpacing.xl,
        AppDimensions.bottomScrollClearance,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.xl),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadius.lgAll,
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.mutedBlue,
                        borderRadius: AppRadius.fullAll,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.folder_outlined,
                            size: 14,
                            color: AppColors.deepNavy,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Text(
                            projectLabel,
                            style: AppTypography.labelMd.copyWith(
                              color: AppColors.deepNavy,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        StatusBadge(
                          type: isDone
                              ? StatusBadgeType.completed
                              : StatusBadgeType.inProgress,
                          completedLabel: l10n.statusCompleted,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        PriorityBadge(
                          horizontalPadding: AppSpacing.md,
                          level: switch (task.priority) {
                            TaskPriority.high => PriorityBadgeLevel.high,
                            TaskPriority.medium => PriorityBadgeLevel.medium,
                            TaskPriority.low => PriorityBadgeLevel.low,
                          },
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  task.title,
                  style: AppTypography.headlineLg.copyWith(
                    color: isDone
                        ? AppColors.onSurfaceVariant
                        : AppColors.deepNavy,
                    decoration: isDone
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  task.description.isEmpty
                      ? l10n.noDescriptionProvided
                      : task.description,
                  style: AppTypography.bodyMd.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          TaskMetadataGrid(task: task),
          const SizedBox(height: AppSpacing.md),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            child: Text(
              l10n.createdDate(
                DateTimeUtils.formatFullDate(task.createdAt, locale),
              ),
              style: AppTypography.bodySm.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.xl),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadius.lgAll,
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(l10n.subtasksTitle, style: AppTypography.titleLg),
                    Text(
                      subtasks.isEmpty
                          ? l10n.noSubtasks
                          : l10n.subtasksProgress(
                              DateTimeUtils.formatInt(
                                task.completedSubtaskCount,
                                locale,
                              ),
                              DateTimeUtils.formatInt(subtasks.length, locale),
                              DateTimeUtils.formatInt(subPct, locale),
                            ),
                      style: AppTypography.monoSm,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                ProjectProgress(progress: task.subtaskProgress, height: 6),
                const SizedBox(height: AppSpacing.lg),
                if (subtasks.isEmpty)
                  Text(l10n.noSubtasksMessage, style: AppTypography.bodySm)
                else
                  ...subtasks.map(
                    (s) => SubtaskChecklistItem(
                      subtask: s,
                      onToggle: (done) {
                        context.read<TaskDetailBloc>().add(
                          TaskDetailSubtaskToggled(
                            subtaskId: s.id,
                            isDone: done,
                          ),
                        );
                      },
                      onDelete: () {
                        context.read<TaskDetailBloc>().add(
                          TaskDetailSubtaskDeleted(s.id),
                        );
                      },
                    ),
                  ),
                const SizedBox(height: AppSpacing.md),
                const Divider(color: AppColors.border),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: AppTextField(
                        controller: _subtaskController,
                        hint: l10n.addSubtaskHint,
                        onSubmitted: (_) => _addSubtask(context),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    AppButton(
                      label: l10n.addSubtaskAction,
                      variant: AppButtonVariant.secondary,
                      fullWidth: false,
                      compact: true,
                      onPressed: () => _addSubtask(context),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _addSubtask(BuildContext context) {
    final text = _subtaskController.text.trim();
    if (text.isEmpty) return;
    context.read<TaskDetailBloc>().add(TaskDetailSubtaskAdded(text));
    _subtaskController.clear();
  }

  Widget _buildBottomAction(BuildContext context, TaskDetailLoaded state) {
    final l10n = context.l10n;
    final isDone = state.task.isCompleted;
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xl,
            vertical: AppSpacing.lg,
          ),
          child: AppButton(
            label: isDone ? l10n.restoreCompletedTask : l10n.markTaskComplete,
            variant: isDone
                ? AppButtonVariant.secondary
                : AppButtonVariant.primary,
            leadingIcon: isDone
                ? Icons.restart_alt_rounded
                : Icons.check_circle_outline_rounded,
            onPressed: () {
              context.read<TaskDetailBloc>().add(
                const TaskDetailCompletionToggled(),
              );
            },
          ),
        ),
      ),
    );
  }
}
