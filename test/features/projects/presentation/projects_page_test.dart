import 'package:bloc_test/bloc_test.dart';
import 'package:daymark/core/design_system/theme/app_theme.dart';
import 'package:daymark/features/projects/domain/entities/project.dart';
import 'package:daymark/features/projects/domain/entities/project_with_stats.dart';
import 'package:daymark/features/projects/domain/enums/project_category.dart';
import 'package:daymark/features/projects/presentation/bloc/project_bloc.dart';
import 'package:daymark/features/projects/presentation/bloc/project_event.dart';
import 'package:daymark/features/projects/presentation/bloc/project_state.dart';
import 'package:daymark/features/projects/presentation/pages/projects_page.dart';
import 'package:daymark/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockProjectBloc extends MockBloc<ProjectEvent, ProjectState>
    implements ProjectBloc {}

void main() {
  setUpAll(() {
    registerFallbackValue(const ProjectsLoadedEvent());
    registerFallbackValue(
      const ProjectCategorySelected(ProjectCategory.client),
    );
  });

  testWidgets(
    'ProjectsPage renders KPI stats, project card, and category filter',
    (tester) async {
      final bloc = MockProjectBloc();
      final item = ProjectWithStats(
        project: ProjectEntity(
          id: 'p1',
          name: 'Product Strategy',
          category: ProjectCategory.product,
          dueDate: DateTime(2026, 12, 12),
          createdAt: DateTime(2026, 12, 5),
        ),
        tasks: const [],
        totalTasks: 4,
        completedTasks: 2,
        progressPercent: 50,
      );

      when(() => bloc.state).thenReturn(
        ProjectsLoaded(
          allProjects: [item],
          visibleProjects: [item],
          totalTasks: 4,
          completedTasks: 2,
          overallProgressPercent: 50,
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: BlocProvider<ProjectBloc>.value(
            value: bloc,
            child: const ProjectsPage(),
          ),
        ),
      );

      expect(find.text('Projects'), findsOneWidget);
      expect(find.text('Product Strategy'), findsOneWidget);
      expect(find.text('2 / 4 tasks completed'), findsOneWidget);

      await tester.tap(find.text('Client'));
      await tester.pump();

      verify(
        () => bloc.add(const ProjectCategorySelected(ProjectCategory.client)),
      ).called(1);
    },
  );
}
