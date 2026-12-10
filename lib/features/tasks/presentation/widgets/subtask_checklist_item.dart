import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/theme/app_colors.dart';
import '../../../../core/design_system/widgets/indicators/task_checkbox.dart';
import '../../../../shared/extensions/context_extensions.dart';
import '../../domain/entities/subtask.dart';

class SubtaskChecklistItem extends StatelessWidget {
  const SubtaskChecklistItem({
    required this.subtask,
    required this.onToggle,
    this.onDelete,
    super.key,
  });

  final SubtaskEntity subtask;
  final ValueChanged<bool> onToggle;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TaskCheckbox(
            value: subtask.isDone,
            label: subtask.title,
            onChanged: (val) => onToggle(val),
          ),
        ),
        if (onDelete != null)
          IconButton(
            onPressed: onDelete,
            tooltip: context.l10n.removeSubtaskTooltip,
            icon: const Icon(
              Icons.close_rounded,
              size: 16,
              color: AppColors.onSurfaceVariant,
            ),
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            padding: EdgeInsets.zero,
          ),
      ],
    );
  }
}
