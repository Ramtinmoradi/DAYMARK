import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/theme/app_colors.dart';
import '../../../../core/design_system/theme/app_typography.dart';
import '../../../../core/design_system/tokens/app_radius.dart';
import '../../../../core/design_system/tokens/app_spacing.dart';
import '../../../../core/design_system/widgets/buttons/app_button.dart';
import '../../../../core/design_system/widgets/inputs/app_dropdown.dart';
import '../../../../core/design_system/widgets/inputs/app_picker_tile.dart';
import '../../../../core/design_system/widgets/inputs/app_text_field.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../../shared/extensions/context_extensions.dart';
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
    )
    onSave,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: AppColors.barrierColor,
      builder: (_) =>
          ProjectFormSheet(existingProject: existingProject, onSave: onSave),
    );
  }

  @override
  State<ProjectFormSheet> createState() => _ProjectFormSheetState();
}

class _ProjectFormSheetState extends State<ProjectFormSheet> {
  late final TextEditingController _nameController;
  late ProjectCategory _category;
  late DateTime _dueDate;
  bool _hasNameError = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.existingProject?.name ?? '',
    );
    _category = widget.existingProject?.category ?? ProjectCategory.product;
    _dueDate =
        widget.existingProject?.dueDate ??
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
      firstDate: DateTimeUtils.pickerFirstDate(_dueDate),
      lastDate: DateTimeUtils.pickerLastDate(_dueDate),
    );
    if (picked != null) {
      setState(() => _dueDate = DateTimeUtils.dateOnly(picked));
    }
  }

  void _submit() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _hasNameError = true);
      return;
    }
    Navigator.of(context).pop();
    widget.onSave(name, _category, _dueDate);
  }

  String _categoryLabel(ProjectCategory c) {
    final l10n = context.l10n;
    return switch (c) {
      ProjectCategory.product => l10n.categoryProduct,
      ProjectCategory.client => l10n.categoryClient,
      ProjectCategory.internal => l10n.categoryInternal,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = context.localeCode;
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
                  isEditing ? l10n.editProjectTitle : l10n.newProjectTitle,
                  style: AppTypography.titleLg,
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  tooltip: l10n.closeModalTooltip,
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
              label: l10n.projectNameLabel,
              hint: l10n.projectNameHint,
              errorText: _hasNameError ? l10n.validationNameRequired : null,
              onChanged: (_) {
                if (_hasNameError) {
                  setState(() => _hasNameError = false);
                }
              },
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: AppDropdown<ProjectCategory>(
                    label: l10n.categoryLabel,
                    value: _category,
                    items: ProjectCategory.values
                        .map(
                          (c) => DropdownMenuItem(
                            value: c,
                            child: Text(_categoryLabel(c)),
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
                    label: l10n.targetDateLabel,
                    valueText: DateTimeUtils.formatShortDate(_dueDate, locale),
                    onTap: _pickDate,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(label: l10n.saveProjectAction, onPressed: _submit),
          ],
        ),
      ),
    );
  }
}
