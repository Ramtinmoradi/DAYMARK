import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/locale/app_locale_cubit.dart';
import '../../../../app/router/route_names.dart';
import '../../../../core/design_system/theme/app_colors.dart';
import '../../../../core/design_system/theme/app_typography.dart';
import '../../../../core/design_system/tokens/app_dimensions.dart';
import '../../../../core/design_system/tokens/app_motion.dart';
import '../../../../core/design_system/tokens/app_radius.dart';
import '../../../../core/design_system/tokens/app_spacing.dart';
import '../../../../core/design_system/widgets/buttons/app_button.dart';
import '../../../../core/design_system/widgets/buttons/app_icon_button.dart';
import '../../../../core/design_system/widgets/common/storage_error_banner.dart';
import '../../../../core/design_system/widgets/inputs/app_text_field.dart';
import '../../../../shared/extensions/context_extensions.dart';
import '../bloc/profile_bloc.dart';
import '../bloc/profile_event.dart';
import '../bloc/profile_state.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final TextEditingController _nameController = TextEditingController();
  bool _initializedField = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _navigateBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(RoutePaths.today);
    }
  }

  void _save(BuildContext context) {
    context.read<ProfileBloc>().add(ProfileNameSubmitted(_nameController.text));
  }

  Future<void> _selectLanguage(BuildContext context, String code) async {
    final cubit = context.read<AppLocaleCubit>();
    if (cubit.state.languageCode == code) return;
    final saved = await cubit.changeLanguage(code);
    if (!context.mounted) return;
    if (saved) {
      context.showDaymarkToast(context.l10n.languageSavedToast);
    } else {
      context.showDaymarkToast(
        cubit.state.errorMessage ?? 'Unable to save language preference.',
        isError: true,
      );
    }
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
              if (!_initializedField) {
                _initializedField = true;
                _nameController.text = state.profile.displayName ?? '';
              }
              if (state.statusMessage != null) {
                context.showDaymarkToast(
                  state.isErrorStatus
                      ? state.statusMessage!
                      : l10n.nameSavedToast,
                  isError: state.isErrorStatus,
                );
              }
            }
          },
          builder: (context, state) {
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xl,
                    AppSpacing.xxl,
                    AppSpacing.xl,
                    AppSpacing.md,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      AppIconButton(
                        icon: Icons.arrow_back_rounded,
                        semanticLabel: l10n.goBackSemantic,
                        onPressed: () => _navigateBack(context),
                      ),
                      Text(l10n.profileTitle, style: AppTypography.titleLg),
                      const SizedBox(width: AppDimensions.iconButtonSize),
                    ],
                  ),
                ),
                Expanded(child: _buildBody(context, state)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, ProfileState state) {
    final l10n = context.l10n;

    if (state is ProfileLoading || state is ProfileInitial) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primaryNavy),
      );
    }

    if (state is ProfileError) {
      return Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: StorageErrorBanner(message: state.message),
      );
    }

    if (state is! ProfileLoaded) {
      return const SizedBox.shrink();
    }

    final currentName = state.profile.hasDisplayName
        ? state.profile.displayName!
        : l10n.noNameSet;
    final validationError = state.validationError != null
        ? l10n.validationNameRequired
        : null;
    final activeLanguageCode = context.select<AppLocaleCubit, String>(
      (cubit) => cubit.state.languageCode,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.xl),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadius.lgAll,
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: const BoxDecoration(
                        color: AppColors.mutedBlue,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.person_outline_rounded,
                        size: 28,
                        color: AppColors.deepNavy,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.displayNameLabel,
                            style: AppTypography.labelMd.copyWith(
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(currentName, style: AppTypography.titleLg),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                AppTextField(
                  controller: _nameController,
                  label: l10n.yourNameLabel,
                  hint: l10n.enterYourNameHint,
                  errorText: validationError,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _save(context),
                ),
                const SizedBox(height: AppSpacing.xl),
                AppButton(
                  label: l10n.saveAction,
                  isLoading: state.isSaving,
                  onPressed: state.isSaving ? null : () => _save(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.xl),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadius.lgAll,
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.languageSectionTitle, style: AppTypography.titleLg),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: _LanguageOptionTile(
                        label: l10n.languageEnglish,
                        isSelected: activeLanguageCode == 'en',
                        onTap: () => _selectLanguage(context, 'en'),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: _LanguageOptionTile(
                        label: l10n.languagePersian,
                        isSelected: activeLanguageCode == 'fa',
                        onTap: () => _selectLanguage(context, 'fa'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguageOptionTile extends StatelessWidget {
  const _LanguageOptionTile({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.defaultAll,
        child: AnimatedContainer(
          duration: AppMotion.stateChange,
          curve: AppMotion.stateChangeCurve,
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.md,
            horizontal: AppSpacing.lg,
          ),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryNavy : AppColors.background,
            borderRadius: AppRadius.defaultAll,
            border: Border.all(
              color: isSelected ? AppColors.primaryNavy : AppColors.border,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: AppTypography.labelLg.copyWith(
              color: isSelected ? AppColors.surface : AppColors.mainText,
            ),
          ),
        ),
      ),
    );
  }
}
