import 'package:flutter/material.dart';

import 'app/app.dart';
import 'app/di/injection.dart';
import 'core/design_system/theme/app_colors.dart';
import 'core/design_system/theme/app_theme.dart';
import 'core/design_system/tokens/app_spacing.dart';
import 'core/design_system/widgets/common/app_empty_state.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await configureDependencies();
    runApp(const DaymarkApp());
  } catch (e) {
    runApp(_StorageStartupFailureApp(errorMessage: e.toString()));
  }
}

class _StorageStartupFailureApp extends StatelessWidget {
  const _StorageStartupFailureApp({required this.errorMessage});

  final String errorMessage;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: AppEmptyState(
              icon: Icons.storage_rounded,
              title: 'Storage Unavailable',
              message:
                  'DAYMARK could not initialize local storage. Details: $errorMessage',
            ),
          ),
        ),
      ),
    );
  }
}
