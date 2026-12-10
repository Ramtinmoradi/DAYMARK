import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/design_system/theme/app_colors.dart';
import '../../../../core/design_system/theme/app_typography.dart';
import '../../../../core/design_system/tokens/app_radius.dart';
import '../../../../core/design_system/tokens/app_spacing.dart';
import '../../../../core/design_system/widgets/buttons/app_button.dart';
import '../../../../core/design_system/widgets/common/storage_error_banner.dart';
import '../../../../core/design_system/widgets/inputs/app_text_field.dart';
import '../../../../shared/extensions/context_extensions.dart';
import '../bloc/profile_bloc.dart';
import '../bloc/profile_event.dart';
import '../bloc/profile_state.dart';

class WelcomeNamePage extends StatefulWidget {
  const WelcomeNamePage({super.key});

  @override
  State<WelcomeNamePage> createState() => _WelcomeNamePageState();
}

class _WelcomeNamePageState extends State<WelcomeNamePage> {
  final TextEditingController _nameController = TextEditingController();
  final FocusNode _nameFocusNode = FocusNode();

  @override
  void dispose() {
    _nameController.dispose();
    _nameFocusNode.dispose();
    super.dispose();
  }

  void _submit() {
    context.read<ProfileBloc>().add(ProfileNameSubmitted(_nameController.text));
  }

  void _skip() {
    context.read<ProfileBloc>().add(const ProfileOnboardingSkipped());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: BlocConsumer<ProfileBloc, ProfileState>(
          listener: (context, state) {
            if (state is ProfileLoaded) {
              if (state.validationError != null) {
                _nameFocusNode.requestFocus();
              } else if (state.onboardingFinished) {
                context.go(RoutePaths.today);
              }
            }
          },
          builder: (context, state) {
            final isSaving = state is ProfileLoaded && state.isSaving;
            final validationError =
                state is ProfileLoaded && state.validationError != null
                ? l10n.validationNameRequired
                : null;
            final statusError =
                state is ProfileLoaded &&
                    state.isErrorStatus &&
                    state.statusMessage != null
                ? state.statusMessage
                : null;

            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 390),
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.xxl),
                    decoration: BoxDecoration(
                      color: AppColors.brandWhite,
                      borderRadius: AppRadius.lgAll,
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Image.asset(
                            AppAssets.primaryLogo,
                            width: 184,
                            height: 184,
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          l10n.welcomeTitle,
                          style: AppTypography.headlineLg,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          l10n.welcomeSubtitle,
                          style: AppTypography.bodyMd.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                        if (statusError != null) ...[
                          const SizedBox(height: AppSpacing.lg),
                          StorageErrorBanner(message: statusError),
                        ],
                        const SizedBox(height: AppSpacing.xl),
                        AppTextField(
                          controller: _nameController,
                          focusNode: _nameFocusNode,
                          label: l10n.yourNameLabel,
                          hint: l10n.enterYourNameHint,
                          errorText: validationError,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _submit(),
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        AppButton(
                          label: l10n.continueAction,
                          isLoading: isSaving,
                          onPressed: isSaving ? null : _submit,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        AppButton(
                          label: l10n.skipForNow,
                          variant: AppButtonVariant.text,
                          onPressed: isSaving ? null : _skip,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
