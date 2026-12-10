import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/design_system/theme/app_colors.dart';
import '../../../../core/design_system/theme/app_typography.dart';
import '../../../../core/design_system/tokens/app_dimensions.dart';
import '../../../../core/design_system/tokens/app_spacing.dart';
import '../../../../core/design_system/widgets/buttons/app_icon_button.dart';
import '../../../../core/design_system/widgets/common/app_empty_state.dart';
import '../../../../core/design_system/widgets/common/storage_error_banner.dart';
import '../../../../core/design_system/widgets/dialogs/app_confirm_dialog.dart';
import '../../../../core/design_system/widgets/indicators/app_filter_chip.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../../shared/extensions/context_extensions.dart';
import '../../domain/entities/project_with_stats.dart';
import '../../domain/enums/project_category.dart';
import '../bloc/project_bloc.dart';
import '../bloc/project_event.dart';
import '../bloc/project_state.dart';
import '../widgets/project_card.dart';
import '../widgets/project_details_sheet.dart';
import '../widgets/project_form_sheet.dart';
import '../widgets/project_stats_row.dart';

class ProjectsPage extends StatelessWidget {
  const ProjectsPage({super.key});

  void _openCreateModal(BuildContext context) {
    ProjectFormSheet.show(
      context,
      onSave: (name, category, dueDate) {
        context.read<ProjectBloc>().add(
          ProjectCreated(name: name, category: category, dueDate: dueDate),
        );
      },
    );
  }

  void _openProjectDetails(BuildContext context, ProjectWithStats item) {
    final l10n = context.l10n;
    ProjectDetailsSheet.show(
      context,
      item: item,
      onTaskTap: (task) async {
        await context.push(
          RoutePaths.taskDetailsLocation(
            task.id,
            returnTo: RoutePaths.projects,
          ),
        );
        if (context.mounted) {
          context.read<ProjectBloc>().add(const ProjectsLoadedEvent());
        }
      },
      onEdit: () {
        ProjectFormSheet.show(
          context,
          existingProject: item.project,
          onSave: (name, category, dueDate) {
            context.read<ProjectBloc>().add(
              ProjectUpdated(
                item.project.copyWith(
                  name: name,
                  category: category,
                  dueDate: dueDate,
                ),
              ),
            );
          },
        );
      },
      onDelete: () async {
        final taskCount = item.tasks.length;
        final message = taskCount > 0
            ? l10n.deleteProjectConfirmWithTasks(taskCount)
            : l10n.deleteProjectConfirmEmpty;

        final confirmed = await AppConfirmDialog.show(
          context,
          title: l10n.deleteProjectConfirmTitle,
          message: message,
          confirmLabel: l10n.deleteProjectAction,
        );
        if (confirmed == true && context.mounted) {
          context.read<ProjectBloc>().add(ProjectDeleted(item.project.id));
        }
      },
    );
  }

  String _categoryLabel(BuildContext context, ProjectCategory cat) {
    final l10n = context.l10n;
    return switch (cat) {
      ProjectCategory.product => l10n.categoryProduct,
      ProjectCategory.client => l10n.categoryClient,
      ProjectCategory.internal => l10n.categoryInternal,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: BlocConsumer<ProjectBloc, ProjectState>(
          listener: (context, state) {
            if (state is ProjectsLoaded) {
              if (state.operationError != null) {
                context.showDaymarkToast(state.operationError!, isError: true);
              } else if (state.operationSuccessCode != null) {
                final msg = switch (state.operationSuccessCode!) {
                  ProjectSuccessCode.created => l10n.projectCreated,
                  ProjectSuccessCode.updated => l10n.projectUpdated,
                  ProjectSuccessCode.deleted => l10n.projectDeleted,
                };
                context.showDaymarkToast(msg);
              }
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
                if (state is ProjectError)
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xl,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: StorageErrorBanner(message: state.message),
                    ),
                  )
                else if (state is ProjectLoading || state is ProjectInitial)
                  const SliverFillRemaining(
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primaryNavy,
                      ),
                    ),
                  )
                else if (state is ProjectsLoaded)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.xl,
                      AppSpacing.sm,
                      AppSpacing.xl,
                      AppDimensions.bottomScrollClearance,
                    ),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        ProjectStatsRow(
                          totalTasks: state.totalTasks,
                          completedTasks: state.completedTasks,
                          progressPercent: state.overallProgressPercent,
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              AppFilterChip(
                                label: l10n.allLabel,
                                isSelected: state.selectedCategory == null,
                                onSelected: () => context
                                    .read<ProjectBloc>()
                                    .add(const ProjectCategorySelected(null)),
                              ),
                              ...ProjectCategory.values.map(
                                (cat) => Padding(
                                  padding: const EdgeInsetsDirectional.only(
                                    start: AppSpacing.sm,
                                  ),
                                  child: AppFilterChip(
                                    label: _categoryLabel(context, cat),
                                    isSelected: state.selectedCategory == cat,
                                    onSelected: () => context
                                        .read<ProjectBloc>()
                                        .add(ProjectCategorySelected(cat)),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        if (state.visibleProjects.isEmpty)
                          AppEmptyState(
                            icon: Icons.folder_off_outlined,
                            title: state.allProjects.isEmpty
                                ? l10n.noProjectsYetTitle
                                : l10n.noProjectsCategoryTitle,
                            message: l10n.noProjectsMessage,
                            actionLabel: l10n.createProjectAction,
                            onAction: () => _openCreateModal(context),
                          )
                        else
                          ...state.visibleProjects.map(
                            (item) => Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.md,
                              ),
                              child: ProjectCard(
                                item: item,
                                onTap: () => _openProjectDetails(context, item),
                              ),
                            ),
                          ),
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

  Widget _buildHeader(BuildContext context, ProjectState state) {
    final l10n = context.l10n;
    final locale = context.localeCode;
    final count = state is ProjectsLoaded ? state.allProjects.length : 0;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.projectsTitle, style: AppTypography.displayLgMobile),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.activeWorkspaces(DateTimeUtils.formatInt(count, locale)),
              style: AppTypography.bodySm.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        AppIconButton(
          icon: Icons.create_new_folder_outlined,
          semanticLabel: l10n.createProjectSemantic,
          onPressed: () => _openCreateModal(context),
        ),
      ],
    );
  }
}
