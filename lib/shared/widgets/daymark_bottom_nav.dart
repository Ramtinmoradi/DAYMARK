import 'package:material_ui/material_ui.dart';

import '../../core/design_system/theme/app_colors.dart';
import '../../core/design_system/theme/app_typography.dart';
import '../../core/design_system/tokens/app_motion.dart';
import '../../core/design_system/tokens/app_spacing.dart';
import '../extensions/context_extensions.dart';

class DaymarkBottomNav extends StatelessWidget {
  const DaymarkBottomNav({
    required this.currentIndex,
    required this.onDestinationSelected,
    super.key,
  });

  final int currentIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = [
      (
        label: l10n.navToday,
        icon: Icons.today_outlined,
        activeIcon: Icons.today,
      ),
      (
        label: l10n.navTasks,
        icon: Icons.checklist_outlined,
        activeIcon: Icons.checklist,
      ),
      (
        label: l10n.navProjects,
        icon: Icons.folder_outlined,
        activeIcon: Icons.folder,
      ),
      (
        label: l10n.navCalendar,
        icon: Icons.calendar_month_outlined,
        activeIcon: Icons.calendar_month,
      ),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: List.generate(items.length, (index) {
              final item = items[index];
              final selected = index == currentIndex;
              final color = selected
                  ? AppColors.primaryNavy
                  : AppColors.onSurfaceVariant;

              return Expanded(
                child: Semantics(
                  button: true,
                  selected: selected,
                  label: item.label,
                  child: InkWell(
                    onTap: () => onDestinationSelected(index),
                    borderRadius: BorderRadius.circular(12),
                    child: AnimatedContainer(
                      duration: AppMotion.stateChange,
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.xs,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            selected ? item.activeIcon : item.icon,
                            size: 22,
                            color: color,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            item.label,
                            style: AppTypography.labelMd.copyWith(color: color),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
