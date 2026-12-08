import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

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
              ProjectCreated(
                name: name,
                category: category,
                dueDate: dueDate,
              ),
            );
      },
    );
  }

  void _openProjectDetails(BuildContext context, ProjectWithStats item) {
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
            ? '$taskCount ${taskCount == 1 ? 'task is' : 'tasks are'} assigned to this project. Deleting it will move ${taskCount == 1 ? 'that task' : 'those tasks'} to Unassigned.'
            : 'No tasks are assigned to this project. This action cannot be undone.';

        final confirmed = await AppConfirmDialog.show(
          context,
          title: 'Delete this project?',
          message: message,
          confirmLabel: 'Delete Project',
        );
        if (confirmed == true && context.mounted) {
          context.read<ProjectBloc>().add(ProjectDeleted(item.project.id));
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: BlocConsumer<ProjectBloc, ProjectState>(
          listener: (context, state) {
            if (state is ProjectsLoaded) {
              if (state.operationError != null) {
                context.showDaymarkToast(state.operationError!, isError: true);
              } else if (state.operationSuccessMessage != null) {
                context.showDaymarkToast(state.operationSuccessMessage!);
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
                                label: 'All',
                                isSelected: state.selectedCategory == null,
                                onSelected: () => context
                                    .read<ProjectBloc>()
                                    .add(const ProjectCategorySelected(null)),
                              ),
                              ...ProjectCategory.values.map(
                                (cat) => Padding(
                                  padding: const EdgeInsets.only(
                                    left: AppSpacing.sm,
                                  ),
                                  child: AppFilterChip(
                                    label: cat.label,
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
                            title: 'No projects in this category',
                            message:
                                'Create a new project to organize your upcoming tasks.',
                            actionLabel: 'Create Project',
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
    final count = state is ProjectsLoaded ? state.allProjects.length : 0;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Projects', style: AppTypography.displayLgMobile),
            const SizedBox(height: AppSpacing.xs),
            Text(
              '$count active workspaces',
              style: AppTypography.bodySm.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        AppIconButton(
          icon: Icons.create_new_folder_outlined,
          semanticLabel: 'Create project',
          onPressed: () => _openCreateModal(context),
        ),
      ],
    );
  }
}
