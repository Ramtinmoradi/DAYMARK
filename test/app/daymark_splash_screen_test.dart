import 'dart:async';

import 'package:daymark/app/splash/daymark_splash_screen.dart';
import 'package:daymark/bootstrap.dart';
import 'package:daymark/core/constants/app_assets.dart';
import 'package:daymark/core/design_system/theme/app_colors.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('shows the exact horizontal logo on the brand background', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: DaymarkSplashScreen(onAnimationComplete: _noop)),
    );

    final image = tester.widget<Image>(find.byType(Image));
    final imageProvider = image.image as AssetImage;
    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));

    expect(imageProvider.assetName, AppAssets.horizontalLogo);
    expect(image.fit, BoxFit.contain);
    expect(scaffold.backgroundColor, AppColors.brandWhite);
    expect(tester.takeException(), isNull);
  });

  testWidgets('fade and scale animation completes once', (tester) async {
    var completions = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: DaymarkSplashScreen(onAnimationComplete: () => completions++),
      ),
    );

    final fadeFinder = find.descendant(
      of: find.byType(DaymarkSplashScreen),
      matching: find.byType(FadeTransition),
    );
    final initialOpacity = tester
        .widget<FadeTransition>(fadeFinder)
        .opacity
        .value;
    expect(initialOpacity, 0);

    await tester.pump(const Duration(milliseconds: 325));
    final midOpacity = tester.widget<FadeTransition>(fadeFinder).opacity.value;
    expect(midOpacity, greaterThan(0));
    expect(midOpacity, lessThan(1));

    await tester.pumpAndSettle();
    expect(completions, 1);
  });

  testWidgets('waits for startup and animation before navigating once', (
    tester,
  ) async {
    final startup = Completer<BootstrapOutcome>();
    var readyBuilds = 0;

    await tester.pumpWidget(
      DaymarkBootstrapApp(
        startup: startup.future,
        readyBuilder: (ready) {
          readyBuilds++;
          return MaterialApp(home: Text(ready.initialLocation));
        },
      ),
    );

    expect(find.byType(DaymarkSplashScreen), findsOneWidget);
    expect(find.byType(Text), findsNothing);

    startup.complete(
      const BootstrapReady(
        initialLocation: '/today',
        initialLanguageCode: 'en',
      ),
    );
    await tester.pump();
    expect(find.byType(DaymarkSplashScreen), findsOneWidget);
    expect(readyBuilds, 0);

    await tester.pumpAndSettle(const Duration(milliseconds: 100));

    expect(find.text('/today'), findsOneWidget);
    expect(readyBuilds, 1);

    await tester.pump(const Duration(milliseconds: 650));
    expect(readyBuilds, 1);
  });
}

void _noop() {}
