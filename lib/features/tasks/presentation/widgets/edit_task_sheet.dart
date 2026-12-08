import 'package:flutter/material.dart';

import '../../../../core/design_system/theme/app_colors.dart';
import '../../../../core/design_system/theme/app_typography.dart';
import '../../../../core/design_system/tokens/app_radius.dart';
import '../../../../core/design_system/tokens/app_spacing.dart';
import '../../../../core/design_system/widgets/buttons/app_button.dart';
import '../../../../core/design_system/widgets/indicators/task_checkbox.dart';
import '../../../../core/design_system/widgets/inputs/app_dropdown.dart';
import '../../../../core/design_system/widgets/inputs/app_picker_tile.dart';
import '../../../../core/design_system/widgets/inputs/app_text_field.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../projects/domain/entities/project.dart';
import '../../domain/entities/task.dart';
import '../../domain/enums/task_priority.dart';

class EditTaskSheet extends StatefulWidget {
  const EditTaskSheet({
    required this.task,
    required this.projects,
    required this.onSave,
    super.key,
  });

  final TaskEntity task;
  final List<ProjectEntity> projects;
  final ValueChanged<TaskEntity> onSave;

  static Future<void> show(
    BuildContext context, {
    required TaskEntity task,
    required List<ProjectEntity> projects,
    required ValueChanged<TaskEntity> onSave,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: AppColors.barrierColor,
      builder: (_) => EditTaskSheet(
        task: task,
        projects: projects,
        onSave: onSave,
      ),
    );
  }

  @override
  State<EditTaskSheet> createState() => _EditTaskSheetState();
}

class _EditTaskSheetState extends State<EditTaskSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _descController;
  late String _selectedProjectId;
  late TaskPriority _selectedPriority;
  late DateTime _selectedDate;
  late String _selectedTime;
  late bool _reminderEnabled;
  late int _reminderOffset;
  String? _titleError;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.task.title);
    _descController = TextEditingController(text: widget.task.description);
    final projectExists = widget.task.projectId != null &&
        widget.projects.any((p) => p.id == widget.task.projectId);
    _selectedProjectId =
        projectExists ? widget.task.projectId! : 'unassigned';
    _selectedPriority = widget.task.priority;
    _selectedDate = widget.task.dueDate;
    _selectedTime = widget.task.dueTime;
    _reminderEnabled = widget.task.reminderEnabled;
    _reminderOffset = widget.task.reminderOffsetMinutes;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() => _selectedDate = DateTimeUtils.dateOnly(picked));
    }
  }

  Future<void> _pickTime() async {
    final t24 = DateTimeUtils.to24Hour(_selectedTime).split(':');
    final initial = TimeOfDay(
      hour: int.tryParse(t24[0]) ?? 10,
      minute: int.tryParse(t24[1]) ?? 30,
    );
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
    );
    if (picked != null) {
      final hh = picked.hour.toString().padLeft(2, '0');
      final mm = picked.minute.toString().padLeft(2, '0');
      setState(() => _selectedTime = DateTimeUtils.to12Hour('$hh:$mm'));
    }
  }

  void _submit() {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _titleError = 'Task title cannot be empty.');
      return;
    }

    final updated = widget.task.copyWith(
      title: title,
      description: _descController.text.trim(),
      projectId: _selectedProjectId == 'unassigned' ? null : _selectedProjectId,
      clearProjectId: _selectedProjectId == 'unassigned',
      priority: _selectedPriority,
      dueDate: _selectedDate,
      dueTime: _selectedTime,
      reminderEnabled: _reminderEnabled,
      reminderOffsetMinutes: _reminderOffset,
    );
    Navigator.of(context).pop();
    widget.onSave(updated);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.xlTop,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      padding: EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.xl,
        AppSpacing.xl,
        AppSpacing.xl + bottomInset,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Edit Task',
                  style: AppTypography.titleLg.copyWith(
                    color: AppColors.deepNavy,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  tooltip: 'Close edit modal',
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.background,
                    minimumSize: const Size(32, 32),
                  ),
                  icon: const Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: AppColors.primaryNavy,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _titleController,
              label: 'Title',
              errorText: _titleError,
              onChanged: (_) {
                if (_titleError != null) {
                  setState(() => _titleError = null);
                }
              },
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _descController,
              label: 'Description',
              maxLines: 2,
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: AppDropdown<String>(
                    label: 'Project',
                    value: _selectedProjectId,
                    items: [
                      ...widget.projects.map(
                        (p) => DropdownMenuItem(
                          value: p.id,
                          child: Text(p.name, overflow: TextOverflow.ellipsis),
                        ),
                      ),
                      const DropdownMenuItem(
                        value: 'unassigned',
                        child: Text('Unassigned'),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _selectedProjectId = val);
                      }
                    },
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AppDropdown<TaskPriority>(
                    label: 'Priority',
                    value: _selectedPriority,
                    items: TaskPriority.values
                        .map(
                          (p) => DropdownMenuItem(
                            value: p,
                            child: Text(p.label),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _selectedPriority = val);
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: AppPickerTile(
                    label: 'Due Date',
                    valueText: DateTimeUtils.formatShortDate(_selectedDate),
                    onTap: _pickDate,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AppPickerTile(
                    label: 'Due Time',
                    valueText: _selectedTime,
                    onTap: _pickTime,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: TaskCheckbox(
                    value: _reminderEnabled,
                    label: 'Reminder',
                    strikethroughOnChecked: false,
                    onChanged: (val) => setState(() => _reminderEnabled = val),
                  ),
                ),
                SizedBox(
                  width: 140,
                  child: AppDropdown<int>(
                    value: _reminderOffset,
                    enabled: _reminderEnabled,
                    items: const [
                      DropdownMenuItem(value: 15, child: Text('15 min before')),
                      DropdownMenuItem(value: 30, child: Text('30 min before')),
                      DropdownMenuItem(value: 60, child: Text('1 hour before')),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _reminderOffset = val);
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: 'Save Changes',
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
