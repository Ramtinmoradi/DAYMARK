import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/design_system/theme/app_colors.dart';
import '../../core/design_system/tokens/app_spacing.dart';
import '../../core/design_system/widgets/common/app_empty_state.dart';
import '../../core/utils/date_time_utils.dart';
import '../../features/calendar/presentation/bloc/calendar_bloc.dart';
import '../../features/calendar/presentation/bloc/calendar_event.dart';
import '../../features/calendar/presentation/pages/calendar_page.dart';
import '../../features/dashboard/presentation/bloc/dashboard_bloc.dart';
import '../../features/dashboard/presentation/bloc/dashboard_event.dart';
import '../../features/dashboard/presentation/pages/today_dashboard_page.dart';
import '../../features/profile/presentation/bloc/profile_bloc.dart';
import '../../features/profile/presentation/bloc/profile_event.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/profile/presentation/pages/welcome_name_page.dart';
import '../../features/projects/presentation/bloc/project_bloc.dart';
import '../../features/projects/presentation/bloc/project_event.dart';
import '../../features/projects/presentation/pages/projects_page.dart';
import '../../features/tasks/presentation/bloc/create_task/create_task_bloc.dart';
import '../../features/tasks/presentation/bloc/create_task/create_task_event.dart';
import '../../features/tasks/presentation/bloc/task_detail/task_detail_bloc.dart';
import '../../features/tasks/presentation/bloc/task_detail/task_detail_event.dart';
import '../../features/tasks/presentation/bloc/task_list/task_list_bloc.dart';
import '../../features/tasks/presentation/bloc/task_list/task_list_event.dart';
import '../../features/tasks/presentation/pages/all_tasks_page.dart';
import '../../features/tasks/presentation/pages/create_task_page.dart';
import '../../features/tasks/presentation/pages/task_details_page.dart';
import '../../shared/extensions/context_extensions.dart';
import '../../shared/widgets/daymark_bottom_nav.dart';
import '../di/injection.dart';
import 'route_names.dart';

class AppRouter {
  AppRouter({String initialLocation = RoutePaths.today})
    : router = _createRouter(initialLocation);

  AppRouter.withRouter(this.router);

  final GoRouter router;

  static const Set<String> _validReturnRoutes = {
    RoutePaths.today,
    RoutePaths.tasks,
    RoutePaths.projects,
    RoutePaths.calendar,
  };

  static String? _sanitizeReturnTo(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    return _validReturnRoutes.contains(raw) ? raw : RoutePaths.today;
  }

  static GoRouter _createRouter(String initialLocation) {
    return GoRouter(
      initialLocation: initialLocation,
      errorBuilder: (context, state) => Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: AppEmptyState(
              icon: Icons.alt_route_rounded,
              title: context.l10n.pageNotFoundTitle,
              message: context.l10n.pageNotFoundMessage(state.uri.toString()),
              actionLabel: context.l10n.goToToday,
              onAction: () => context.go(RoutePaths.today),
            ),
          ),
        ),
      ),
      routes: [
        GoRoute(
          path: RoutePaths.welcome,
          name: RouteNames.welcome,
          builder: (context, state) => BlocProvider(
            create: (_) =>
                getIt<ProfileBloc>()..add(const ProfileLoadedEvent()),
            child: const WelcomeNamePage(),
          ),
        ),
        GoRoute(
          path: RoutePaths.profile,
          name: RouteNames.profile,
          builder: (context, state) => BlocProvider(
            create: (_) =>
                getIt<ProfileBloc>()..add(const ProfileLoadedEvent()),
            child: const ProfilePage(),
          ),
        ),
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) {
            return _PrimaryShell(navigationShell: navigationShell);
          },
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: RoutePaths.today,
                  name: RouteNames.today,
                  builder: (context, state) => BlocProvider(
                    create: (_) =>
                        getIt<DashboardBloc>()
                          ..add(const DashboardLoadedEvent()),
                    child: const TodayDashboardPage(),
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: RoutePaths.tasks,
                  name: RouteNames.tasks,
                  builder: (context, state) => BlocProvider(
                    create: (_) =>
                        getIt<TaskListBloc>()..add(const TaskListLoadedEvent()),
                    child: const AllTasksPage(),
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: RoutePaths.projects,
                  name: RouteNames.projects,
                  builder: (context, state) => BlocProvider(
                    create: (_) =>
                        getIt<ProjectBloc>()..add(const ProjectsLoadedEvent()),
                    child: const ProjectsPage(),
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: RoutePaths.calendar,
                  name: RouteNames.calendar,
                  builder: (context, state) => BlocProvider(
                    create: (_) =>
                        getIt<CalendarBloc>()..add(const CalendarInitialized()),
                    child: const CalendarPage(),
                  ),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: RoutePaths.createTask,
          name: RouteNames.createTask,
          builder: (context, state) {
            final returnTo = _sanitizeReturnTo(
              state.uri.queryParameters['returnTo'],
            );
            final initialDate = DateTimeUtils.tryParseLocalDate(
              state.uri.queryParameters['date'],
            );
            return BlocProvider(
              create: (_) =>
                  getIt<CreateTaskBloc>()
                    ..add(CreateTaskInitialized(initialDate: initialDate)),
              child: CreateTaskPage(
                returnTo: returnTo,
                initialDate: initialDate,
              ),
            );
          },
        ),
        GoRoute(
          path: RoutePaths.taskDetails,
          name: RouteNames.taskDetails,
          builder: (context, state) {
            final id = state.pathParameters['id'] ?? '';
            final returnTo = _sanitizeReturnTo(
              state.uri.queryParameters['returnTo'],
            );
            return BlocProvider(
              create: (_) =>
                  getIt<TaskDetailBloc>()..add(TaskDetailLoadedEvent(id)),
              child: TaskDetailsPage(taskId: id, returnTo: returnTo),
            );
          },
        ),
      ],
    );
  }
}

class _PrimaryShell extends StatelessWidget {
  const _PrimaryShell({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _onTabSelected(BuildContext context, int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: DaymarkBottomNav(
        currentIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) => _onTabSelected(context, index),
      ),
    );
  }
}
