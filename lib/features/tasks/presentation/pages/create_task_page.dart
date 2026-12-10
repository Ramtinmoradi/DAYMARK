import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/router/route_names.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/design_system/theme/app_colors.dart';
import '../../../../core/design_system/theme/app_typography.dart';
import '../../../../core/design_system/tokens/app_dimensions.dart';
import '../../../../core/design_system/tokens/app_motion.dart';
import '../../../../core/design_system/tokens/app_radius.dart';
import '../../../../core/design_system/tokens/app_spacing.dart';
import '../../../../core/design_system/widgets/buttons/app_button.dart';
import '../../../../core/design_system/widgets/buttons/app_icon_button.dart';
import '../../../../core/design_system/widgets/common/storage_error_banner.dart';
import '../../../../core/design_system/widgets/dialogs/app_confirm_dialog.dart';
import '../../../../core/design_system/widgets/indicators/app_filter_chip.dart';
import '../../../../core/design_system/widgets/inputs/app_picker_tile.dart';
import '../../../../core/design_system/widgets/inputs/app_text_field.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../../shared/extensions/context_extensions.dart';
import '../../../reminders/domain/entities/reminder_schedule_result.dart';
import '../../../reminders/domain/usecases/open_reminder_settings.dart';
import '../../domain/enums/task_priority.dart';
import '../bloc/create_task/create_task_bloc.dart';
import '../bloc/create_task/create_task_event.dart';
import '../bloc/create_task/create_task_state.dart';

class CreateTaskPage extends StatefulWidget {
  const CreateTaskPage({this.returnTo, this.initialDate, super.key});

  final String? returnTo;
  final DateTime? initialDate;

  @override
  State<CreateTaskPage> createState() => _CreateTaskPageState();
}

class _CreateTaskPageState extends State<CreateTaskPage> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final FocusNode _titleFocusNode = FocusNode();

  String? _selectedProjectId;
  bool _projectInitialized = false;
  late DateTime _dueDate;
  String _dueTime = AppConstants.defaultDueTime;
  TaskPriority _priority = TaskPriority.high;
  bool _reminderEnabled = true;
  int _reminderOffsetMinutes = AppConstants.defaultReminderOffsetMinutes;
  bool _isDirty = false;

  @override
  void initState() {
    super.initState();
    _dueDate =
        widget.initialDate ?? DateTimeUtils.addDays(DateTimeUtils.today(), 1);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _titleFocusNode.dispose();
    super.dispose();
  }

  void _exitPage() {
    if (context.canPop()) {
      context.pop();
    } else if (widget.returnTo != null && widget.returnTo!.isNotEmpty) {
      context.go(widget.returnTo!);
    } else {
      context.go(RoutePaths.today);
    }
  }

  Future<void> _handleClose() async {
    if (!_isDirty) {
      _exitPage();
      return;
    }
    final l10n = context.l10n;
    final discard = await AppConfirmDialog.show(
      context,
      title: l10n.discardTaskTitle,
      message: l10n.discardTaskMessage,
      confirmLabel: l10n.discardAction,
      cancelLabel: l10n.keepEditingAction,
    );
    if (discard == true && mounted) {
      _exitPage();
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTimeUtils.pickerFirstDate(_dueDate),
      lastDate: DateTimeUtils.pickerLastDate(_dueDate),
    );
    if (picked != null) {
      setState(() {
        _isDirty = true;
        _dueDate = DateTimeUtils.dateOnly(picked);
      });
    }
  }

  Future<void> _pickTime() async {
    final t24 = DateTimeUtils.to24Hour(_dueTime).split(':');
    final initial = TimeOfDay(
      hour: int.tryParse(t24[0]) ?? 10,
      minute: int.tryParse(t24[1]) ?? 30,
    );
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked != null) {
      final hh = picked.hour.toString().padLeft(2, '0');
      final mm = picked.minute.toString().padLeft(2, '0');
      setState(() {
        _isDirty = true;
        _dueTime = DateTimeUtils.to12Hour('$hh:$mm');
      });
    }
  }

  void _submit() {
    context.read<CreateTaskBloc>().add(
      CreateTaskSubmitted(
        title: _titleController.text,
        description: _descController.text,
        projectId: _selectedProjectId,
        priority: _priority,
        dueDate: _dueDate,
        dueTime: _dueTime,
        reminderEnabled: _reminderEnabled,
        reminderOffsetMinutes: _reminderOffsetMinutes,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<CreateTaskBloc, CreateTaskState>(
      listener: (context, state) {
        if (!_projectInitialized && state.projects.isNotEmpty) {
          _projectInitialized = true;
          _selectedProjectId = state.projects.first.id;
        }
        if (state.validationError != null) {
          _titleFocusNode.requestFocus();
        }
        if (state.status == CreateTaskStatus.success) {
          _isDirty = false;
        }
      },
      builder: (context, state) {
        final isSubmitting = state.status == CreateTaskStatus.submitting;
        return PopScope(
          canPop: !_isDirty,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) {
              _handleClose();
            }
          },
          child: Scaffold(
            backgroundColor: AppColors.background,
            body: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  _buildHeader(context),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.xl,
                        AppSpacing.sm,
                        AppSpacing.xl,
                        AppDimensions.bottomScrollClearance,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (state.status == CreateTaskStatus.success &&
                              state.createdTask != null) ...[
                            _buildSuccessBanner(context, state.createdTask!.id),
                            if (state.reminderScheduleStatus ==
                                    ReminderScheduleStatus.permissionDenied ||
                                state.reminderScheduleStatus ==
                                    ReminderScheduleStatus.skippedPast) ...[
                              const SizedBox(height: AppSpacing.sm),
                              _buildReminderNoticeBanner(
                                context,
                                state.reminderScheduleStatus!,
                              ),
                            ],
                            const SizedBox(height: AppSpacing.md),
                          ],
                          if (state.errorMessage != null) ...[
                            StorageErrorBanner(message: state.errorMessage!),
                            const SizedBox(height: AppSpacing.md),
                          ],
                          _buildTitleAndDescCard(context, state),
                          const SizedBox(height: AppSpacing.xl),
                          _buildProjectSelection(context, state),
                          const SizedBox(height: AppSpacing.xl),
                          _buildDateTimeRow(context),
                          const SizedBox(height: AppSpacing.xl),
                          _buildPrioritySelection(context),
                          const SizedBox(height: AppSpacing.xl),
                          _buildReminderCard(context),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            bottomNavigationBar: Container(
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
                    label: isSubmitting ? l10n.savingTask : l10n.createTask,
                    isLoading: isSubmitting,
                    onPressed: isSubmitting ? null : _submit,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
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
            icon: Icons.close_rounded,
            semanticLabel: l10n.cancelAndGoBackSemantic,
            onPressed: _handleClose,
          ),
          Text(l10n.createNewTaskTitle, style: AppTypography.titleLg),
          const SizedBox(width: AppDimensions.iconButtonSize),
        ],
      ),
    );
  }

  Widget _buildSuccessBanner(BuildContext context, String createdTaskId) {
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
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(
                Icons.check_circle_outline,
                size: 20,
                color: AppColors.success,
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                l10n.taskSaved,
                style: AppTypography.bodySm.copyWith(color: AppColors.success),
              ),
            ],
          ),
          Row(
            children: [
              GestureDetector(
                onTap: () => context.push(
                  RoutePaths.taskDetailsLocation(
                    createdTaskId,
                    returnTo: widget.returnTo ?? RoutePaths.today,
                  ),
                ),
                child: Text(
                  l10n.viewTask,
                  style: AppTypography.labelMd.copyWith(
                    color: AppColors.deepNavy,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              GestureDetector(
                onTap: () => context.go(RoutePaths.tasks),
                child: Text(
                  l10n.allTasksTitle,
                  style: AppTypography.labelMd.copyWith(
                    color: AppColors.primaryNavy,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReminderNoticeBanner(
    BuildContext context,
    ReminderScheduleStatus status,
  ) {
    final l10n = context.l10n;
    final isDenied = status == ReminderScheduleStatus.permissionDenied;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.softOrangeBg,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: AppColors.accentOrange),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.notifications_off_outlined,
            size: 18,
            color: AppColors.onSoftOrange,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              isDenied
                  ? l10n.reminderPermissionDeniedBanner
                  : l10n.reminderSkippedPastBanner,
              style: AppTypography.bodySm.copyWith(
                color: AppColors.onSoftOrange,
              ),
            ),
          ),
          if (isDenied) ...[
            const SizedBox(width: AppSpacing.sm),
            TextButton(
              onPressed: () {
                getIt<OpenReminderSettings>()(const NoParams());
              },
              child: Text(
                l10n.reminderOpenSettings,
                style: AppTypography.labelMd.copyWith(
                  color: AppColors.deepNavy,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTitleAndDescCard(BuildContext context, CreateTaskState state) {
    final l10n = context.l10n;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          AppTextField(
            controller: _titleController,
            focusNode: _titleFocusNode,
            label: l10n.taskTitleLabel,
            isRequired: true,
            hint: l10n.taskTitleHint,
            errorText: state.validationError != null
                ? l10n.validationTaskTitleRequired
                : null,
            onChanged: (_) => setState(() => _isDirty = true),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppTextField(
            controller: _descController,
            label: l10n.descriptionOptionalLabel,
            hint: l10n.descriptionHint,
            maxLines: 3,
            onChanged: (_) => setState(() => _isDirty = true),
          ),
        ],
      ),
    );
  }

  Widget _buildProjectSelection(BuildContext context, CreateTaskState state) {
    final l10n = context.l10n;
    final options = <(String?, String)>[
      ...state.projects.map((p) => (p.id, p.name)),
      (null, l10n.unassignedLabel),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.projectLabel,
          style: AppTypography.labelMd.copyWith(color: AppColors.deepNavy),
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: options.map((opt) {
            final isSelected = _selectedProjectId == opt.$1;
            return AppFilterChip(
              label: opt.$2,
              isSelected: isSelected,
              onSelected: () {
                setState(() {
                  _isDirty = true;
                  _selectedProjectId = opt.$1;
                });
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildDateTimeRow(BuildContext context) {
    final l10n = context.l10n;
    final locale = context.localeCode;
    return Row(
      children: [
        Expanded(
          child: AppPickerTile(
            label: l10n.dueDateLabel,
            valueText: DateTimeUtils.formatShortDate(_dueDate, locale),
            onTap: _pickDate,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: AppPickerTile(
            label: l10n.dueTimeLabel,
            valueText: DateTimeUtils.formatDisplayTime(_dueTime, locale),
            onTap: _pickTime,
          ),
        ),
      ],
    );
  }

  Widget _buildPrioritySelection(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.priorityLabel,
          style: AppTypography.labelMd.copyWith(color: AppColors.deepNavy),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: TaskPriority.values.map((p) {
            final selected = _priority == p;
            final isHighSelected = selected && p == TaskPriority.high;
            final bg = isHighSelected
                ? AppColors.softOrangeBg
                : (selected ? AppColors.primaryNavy : AppColors.surface);
            final borderColor = isHighSelected
                ? AppColors.accentOrange
                : (selected ? AppColors.primaryNavy : AppColors.border);
            final textColor = isHighSelected
                ? AppColors.onSoftOrange
                : (selected ? AppColors.surface : AppColors.onSurfaceVariant);

            final pLabel = switch (p) {
              TaskPriority.high => l10n.priorityHigh,
              TaskPriority.medium => l10n.priorityMedium,
              TaskPriority.low => l10n.priorityLow,
            };

            return Expanded(
              child: Padding(
                padding: EdgeInsetsDirectional.only(
                  end: p == TaskPriority.high ? 0 : AppSpacing.sm,
                ),
                child: Semantics(
                  button: true,
                  selected: selected,
                  label: l10n.priorityGroup(pLabel),
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        _isDirty = true;
                        _priority = p;
                      });
                    },
                    borderRadius: AppRadius.defaultAll,
                    child: AnimatedContainer(
                      duration: AppMotion.stateChange,
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.md,
                        horizontal: AppSpacing.sm,
                      ),
                      decoration: BoxDecoration(
                        color: bg,
                        borderRadius: AppRadius.defaultAll,
                        border: Border.all(color: borderColor),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (p == TaskPriority.high) ...[
                            Icon(
                              Icons.flag_outlined,
                              size: 16,
                              color: isHighSelected
                                  ? AppColors.accentOrange
                                  : AppColors.onSurfaceVariant,
                            ),
                            const SizedBox(width: AppSpacing.xs),
                          ],
                          Text(
                            pLabel,
                            style: AppTypography.labelMd.copyWith(
                              color: textColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildReminderCard(BuildContext context) {
    final l10n = context.l10n;
    final locale = context.localeCode;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.mutedBlue,
                  borderRadius: AppRadius.defaultAll,
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.notifications_active_outlined,
                  size: 20,
                  color: AppColors.deepNavy,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.reminderPreferenceTitle,
                      style: AppTypography.titleMd.copyWith(
                        color: AppColors.deepNavy,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      !_reminderEnabled
                          ? l10n.remindersOff
                          : (_reminderOffsetMinutes == 0
                                ? l10n.reminderAtDueTime
                                : l10n.reminderMinutesBeforeDue(
                                    DateTimeUtils.formatInt(
                                      _reminderOffsetMinutes,
                                      locale,
                                    ),
                                  )),
                      style: AppTypography.bodySm,
                    ),
                  ],
                ),
              ),
              Switch.adaptive(
                value: _reminderEnabled,
                activeThumbColor: AppColors.surface,
                activeTrackColor: AppColors.primaryNavy,
                onChanged: (val) {
                  setState(() {
                    _isDirty = true;
                    _reminderEnabled = val;
                  });
                },
              ),
            ],
          ),
          if (_reminderEnabled) ...[
            const SizedBox(height: AppSpacing.md),
            const Divider(color: AppColors.border),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: AppConstants.reminderOffsets.map((offset) {
                final selected = _reminderOffsetMinutes == offset;
                final label = switch (offset) {
                  0 => l10n.reminderAtDueTimeShort,
                  15 => l10n.reminder15Min,
                  60 => l10n.reminder1Hour,
                  _ => l10n.reminder30Min,
                };
                return Expanded(
                  child: Padding(
                    padding: EdgeInsetsDirectional.only(
                      end: offset == AppConstants.reminderOffsets.last
                          ? 0
                          : AppSpacing.sm,
                    ),
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          _isDirty = true;
                          _reminderOffsetMinutes = offset;
                        });
                      },
                      borderRadius: AppRadius.defaultAll,
                      child: AnimatedContainer(
                        duration: AppMotion.stateChange,
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.xs + 2,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.mutedBlue
                              : AppColors.background,
                          borderRadius: AppRadius.defaultAll,
                          border: Border.all(
                            color: selected
                                ? AppColors.primaryNavy
                                : AppColors.border,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          label,
                          style: AppTypography.labelMd.copyWith(
                            color: selected
                                ? AppColors.deepNavy
                                : AppColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }
}
