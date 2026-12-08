import 'package:flutter/material.dart';

import '../../../../core/design_system/theme/app_colors.dart';
import '../../../../core/design_system/theme/app_typography.dart';
import '../../../../core/design_system/tokens/app_radius.dart';
import '../../../../core/design_system/tokens/app_spacing.dart';
import '../../../../core/design_system/widgets/buttons/app_button.dart';
import '../../../../core/design_system/widgets/inputs/app_dropdown.dart';
import '../../../../core/design_system/widgets/inputs/app_picker_tile.dart';
import '../../../../core/design_system/widgets/inputs/app_text_field.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../domain/entities/project.dart';
import '../../domain/enums/project_category.dart';

class ProjectFormSheet extends StatefulWidget {
  const ProjectFormSheet({
    this.existingProject,
    required this.onSave,
    super.key,
  });

  final ProjectEntity? existingProject;
  final void Function(String name, ProjectCategory category, DateTime dueDate)
      onSave;

  static Future<void> show(
    BuildContext context, {
    ProjectEntity? existingProject,
    required void Function(
      String name,
      ProjectCategory category,
      DateTime dueDate,
    ) onSave,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: AppColors.barrierColor,
      builder: (_) => ProjectFormSheet(
        existingProject: existingProject,
        onSave: onSave,
      ),
    );
  }

  @override
  State<ProjectFormSheet> createState() => _ProjectFormSheetState();
}

class _ProjectFormSheetState extends State<ProjectFormSheet> {
  late final TextEditingController _nameController;
  late ProjectCategory _category;
  late DateTime _dueDate;
  String? _nameError;

  @override
  void initState() {
    super.initState();
    _nameController =
        TextEditingController(text: widget.existingProject?.name ?? '');
    _category = widget.existingProject?.category ?? ProjectCategory.product;
    _dueDate = widget.existingProject?.dueDate ??
        DateTimeUtils.addDays(DateTimeUtils.today(), 14);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() => _dueDate = DateTimeUtils.dateOnly(picked));
    }
  }

  void _submit() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = 'Please enter a project name.');
      return;
    }
    Navigator.of(context).pop();
    widget.onSave(name, _category, _dueDate);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final isEditing = widget.existingProject != null;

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
                  isEditing ? 'Edit Project' : 'New Project',
                  style: AppTypography.titleLg,
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  tooltip: 'Close modal',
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
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              controller: _nameController,
              label: 'Project Name',
              hint: 'e.g. Q1 Marketing Launch',
              errorText: _nameError,
              onChanged: (_) {
                if (_nameError != null) {
                  setState(() => _nameError = null);
                }
              },
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: AppDropdown<ProjectCategory>(
                    label: 'Category',
                    value: _category,
                    items: ProjectCategory.values
                        .map(
                          (c) => DropdownMenuItem(
                            value: c,
                            child: Text(c.label),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _category = val);
                    },
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AppPickerTile(
                    label: 'Target Date',
                    valueText: DateTimeUtils.formatShortDate(_dueDate),
                    onTap: _pickDate,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: 'Save Project',
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
