import 'package:daymark/core/constants/app_assets.dart';
import 'package:daymark/core/design_system/theme/app_colors.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('uses official DAYMARK brand colors', () {
    expect(AppColors.primaryNavy, const Color(0xFF172639));
    expect(AppColors.accentOrange, const Color(0xFFDB8E56));
    expect(AppColors.brandWhite, const Color(0xFFF4F5F9));
  });

  testWidgets('all original branding assets render without errors', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              Image(
                image: AssetImage(AppAssets.primaryLogo),
                width: 120,
                height: 120,
              ),
              Image(
                image: AssetImage(AppAssets.appIcon),
                width: 120,
                height: 120,
              ),
              Image(
                image: AssetImage(AppAssets.horizontalLogo),
                width: 240,
                height: 120,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(Image), findsNWidgets(3));
  });
}
