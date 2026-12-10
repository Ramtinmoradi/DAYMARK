import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/locale/app_locale_cubit.dart';
import '../../../../app/router/route_names.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/design_system/theme/app_colors.dart';
import '../../../../core/design_system/theme/app_typography.dart';
import '../../../../core/design_system/tokens/app_dimensions.dart';
import '../../../../core/design_system/tokens/app_motion.dart';
import '../../../../core/design_system/tokens/app_radius.dart';
import '../../../../core/design_system/tokens/app_spacing.dart';
import '../../../../core/design_system/widgets/buttons/app_button.dart';
import '../../../../core/design_system/widgets/buttons/app_icon_button.dart';
import '../../../../core/design_system/widgets/common/storage_error_banner.dart';
import '../../../../core/design_system/widgets/dialogs/app_confirm_dialog.dart';
import '../../../../core/design_system/widgets/inputs/app_dropdown.dart';
import '../../../../core/design_system/widgets/inputs/app_text_field.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../../../../shared/extensions/context_extensions.dart';
import '../../../backup/domain/usecases/export_backup_json.dart';
import '../../../backup/domain/usecases/import_backup_json.dart';
import '../../../backup/domain/usecases/pick_backup_file.dart';
import '../../../backup/domain/usecases/save_backup_file.dart';
import '../../../backup/domain/usecases/validate_backup_json.dart';
import '../../../reminders/domain/entities/reminder_permission_status.dart';
import '../../../reminders/domain/usecases/get_reminder_permission_status.dart';
import '../../../reminders/domain/usecases/open_reminder_settings.dart';
import '../../../reminders/domain/usecases/request_reminder_permissions.dart';
import '../../../reminders/presentation/bloc/reminder_preferences_bloc.dart';
import '../../../reminders/presentation/bloc/reminder_preferences_event.dart';
import '../../../reminders/presentation/bloc/reminder_preferences_state.dart';
import '../bloc/profile_bloc.dart';
import '../bloc/profile_event.dart';
import '../bloc/profile_state.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> with WidgetsBindingObserver {
  final TextEditingController _nameController = TextEditingController();
  bool _initializedField = false;
  bool _backupBusy = false;
  bool _permissionBusy = false;
  ReminderPermissionInfo? _permissionInfo;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadPermissionStatus();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _nameController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadPermissionStatus();
    }
  }

  Future<void> _loadPermissionStatus() async {
    if (!mounted) return;
    final result = await getIt<GetReminderPermissionStatus>()(const NoParams());
    if (!mounted) return;
    result.fold(
      onFailure: (_) {
        context.showDaymarkToast(
          context.l10n.reminderPermissionStatusError,
          isError: true,
        );
      },
      onSuccess: (info) => setState(() => _permissionInfo = info),
    );
  }

  Future<void> _handlePermissionAction(BuildContext context) async {
    if (_permissionBusy) return;
    setState(() => _permissionBusy = true);
    final info = _permissionInfo;
    final result = info?.state == ReminderPermissionState.permanentlyDenied
        ? await getIt<OpenReminderSettings>()(const NoParams())
        : await getIt<RequestReminderPermissions>()(const NoParams());
    if (!context.mounted) return;
    setState(() => _permissionBusy = false);
    result.fold(
      onFailure: (_) => context.showDaymarkToast(
        context.l10n.reminderPermissionActionError,
        isError: true,
      ),
      onSuccess: (_) => _loadPermissionStatus(),
    );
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
        cubit.state.errorMessage ?? context.l10n.languageSaveError,
        isError: true,
      );
    }
  }

  Future<void> _exportBackup(BuildContext context) async {
    if (_backupBusy) return;
    setState(() => _backupBusy = true);
    final result = await getIt<ExportBackupJson>()(const NoParams());
    if (!context.mounted) return;
    setState(() => _backupBusy = false);

    result.fold(
      onFailure: (failure) =>
          context.showDaymarkToast(failure.message, isError: true),
      onSuccess: (jsonStr) async {
        final fileName =
            'daymark_backup_${DateTimeUtils.toIsoDate(DateTimeUtils.today())}.json';
        final saveResult = await getIt<SaveBackupFile>()(
          SaveBackupFileParams(
            json: jsonStr,
            fileName: fileName,
            dialogTitle: context.l10n.saveBackupFileDialog,
          ),
        );
        if (!context.mounted) return;
        saveResult.fold(
          onFailure: (failure) => context.showDaymarkToast(
            failure is BackupFileFailure && failure.code == 'save'
                ? context.l10n.backupFileSaveError
                : failure.message,
            isError: true,
          ),
          onSuccess: (path) {
            if (path != null && path.isNotEmpty) {
              context.showDaymarkToast(context.l10n.backupFileSavedToast);
            }
          },
        );
      },
    );
  }

  Future<void> _restoreBackup(BuildContext context) async {
    if (_backupBusy) return;
    final l10n = context.l10n;
    final locale = context.localeCode;

    setState(() => _backupBusy = true);
    final fileResult = await getIt<PickBackupFile>()(const NoParams());
    if (!context.mounted) return;
    setState(() => _backupBusy = false);
    if (fileResult.isFailure) {
      final failure = fileResult.failureOrNull!;
      context.showDaymarkToast(
        failure is BackupFileFailure && failure.code == 'pick'
            ? l10n.backupFilePickError
            : failure.message,
        isError: true,
      );
      return;
    }
    final rawJson = fileResult.valueOrNull;
    if (rawJson == null || rawJson.trim().isEmpty) return;

    setState(() => _backupBusy = true);
    final previewResult = await getIt<ValidateBackupJson>()(
      ValidateBackupJsonParams(rawJson: rawJson),
    );
    if (!context.mounted) return;
    setState(() => _backupBusy = false);

    if (previewResult.isFailure) {
      final failure = previewResult.failureOrNull!;
      final msg =
          failure is BackupValidationFailure &&
              failure.code == 'backup_duplicate_id'
          ? l10n.backupDuplicateIdError
          : l10n.backupInvalidError;
      context.showDaymarkToast(msg, isError: true);
      return;
    }

    final preview = previewResult.valueOrNull!;
    final confirmed = await AppConfirmDialog.show(
      context,
      title: l10n.restoreConfirmTitle,
      message: l10n.restoreConfirmMessage(
        DateTimeUtils.formatInt(preview.taskCount, locale),
        DateTimeUtils.formatInt(preview.projectCount, locale),
      ),
      confirmLabel: l10n.restoreConfirmAction,
      cancelLabel: l10n.cancelAction,
    );
    if (confirmed != true || !context.mounted) return;

    setState(() => _backupBusy = true);
    final importResult = await getIt<ImportBackupJson>()(
      ImportBackupJsonParams(rawJson: rawJson),
    );
    if (!context.mounted) return;
    setState(() => _backupBusy = false);

    await importResult.fold<Future<void>>(
      onFailure: (failure) async {
        context.showDaymarkToast(failure.message, isError: true);
      },
      onSuccess: (summary) async {
        if (summary.languageCode != null) {
          await context.read<AppLocaleCubit>().changeLanguage(
            summary.languageCode!,
          );
        }
        if (!context.mounted) return;
        _initializedField = false;
        context.read<ProfileBloc>().add(const ProfileLoadedEvent());
        final updatedL10n = context.l10n;
        final updatedLocale = context.localeCode;
        context.showDaymarkToast(
          updatedL10n.restoreSuccessToast(
            DateTimeUtils.formatInt(summary.taskCount, updatedLocale),
            DateTimeUtils.formatInt(summary.projectCount, updatedLocale),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocProvider(
      create: (_) =>
          getIt<ReminderPreferencesBloc>()
            ..add(const ReminderPreferencesLoadRequested()),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: BlocConsumer<ProfileBloc, ProfileState>(
            listener: (context, state) {
              if (state is ProfileLoaded) {
                if (!_initializedField) {
                  _initializedField = true;
                  _nameController.text = state.profile.displayName ?? '';
                }
                if (state.isErrorStatus && state.statusMessage != null) {
                  context.showDaymarkToast(state.statusMessage!, isError: true);
                } else if (state.statusCode == ProfileStatusCode.nameSaved) {
                  context.showDaymarkToast(l10n.nameSavedToast);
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
          _buildNotificationSettings(context),
          const SizedBox(height: AppSpacing.xl),
          _buildAboutSection(context),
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
                Text(l10n.backupRestoreTitle, style: AppTypography.titleLg),
                const SizedBox(height: AppSpacing.xs),
                Text(l10n.backupRestoreSubtitle, style: AppTypography.bodySm),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: l10n.exportBackupAction,
                        isLoading: _backupBusy,
                        onPressed: _backupBusy
                            ? null
                            : () => _exportBackup(context),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: AppButton(
                        label: l10n.restoreBackupAction,
                        variant: AppButtonVariant.secondary,
                        isLoading: _backupBusy,
                        onPressed: _backupBusy
                            ? null
                            : () => _restoreBackup(context),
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

  Widget _buildAboutSection(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.brandWhite,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.asset(
            AppAssets.horizontalLogo,
            height: 96,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(l10n.aboutDaymarkTitle, style: AppTypography.titleLg),
          const SizedBox(height: AppSpacing.xs),
          Text(l10n.aboutDaymarkDescription, style: AppTypography.bodySm),
        ],
      ),
    );
  }

  Widget _buildNotificationSettings(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<ReminderPreferencesBloc, ReminderPreferencesState>(
      listener: (context, state) {
        if (state is ReminderPreferencesLoaded) {
          if (state.didSave) {
            context.showDaymarkToast(l10n.snoozeDurationSavedToast);
          } else if (state.errorMessage != null) {
            context.showDaymarkToast(
              l10n.snoozeDurationSaveError,
              isError: true,
            );
          }
        } else if (state is ReminderPreferencesError) {
          context.showDaymarkToast(l10n.snoozeDurationLoadError, isError: true);
        }
      },
      builder: (context, preferencesState) {
        final info = _permissionInfo;
        final statusText = switch (info?.state) {
          null => l10n.reminderPermissionStatusLoading,
          ReminderPermissionState.notRequested =>
            l10n.reminderPermissionNotRequested,
          ReminderPermissionState.granted => l10n.reminderPermissionGranted,
          ReminderPermissionState.denied => l10n.reminderPermissionDenied,
          ReminderPermissionState.permanentlyDenied =>
            l10n.reminderPermissionPermanentlyDenied,
          ReminderPermissionState.unsupported =>
            l10n.reminderPermissionUnsupported,
        };
        final needsAction =
            info?.state == ReminderPermissionState.notRequested ||
            info?.state == ReminderPermissionState.denied ||
            info?.state == ReminderPermissionState.permanentlyDenied;
        final actionLabel =
            info?.state == ReminderPermissionState.permanentlyDenied
            ? l10n.reminderOpenSettings
            : l10n.reminderEnableNotifications;
        final snoozeMinutes = preferencesState is ReminderPreferencesLoaded
            ? preferencesState.snoozeDurationMinutes
            : 30;

        return Container(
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
              Text(l10n.reminderPermissionTitle, style: AppTypography.titleLg),
              const SizedBox(height: AppSpacing.xs),
              Text(statusText, style: AppTypography.bodySm),
              if (info?.state == ReminderPermissionState.granted &&
                  !info!.exactAlarmsGranted) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  l10n.reminderExactAlarmUnavailable,
                  style: AppTypography.bodySm.copyWith(
                    color: AppColors.onSoftOrange,
                  ),
                ),
              ],
              if (needsAction) ...[
                const SizedBox(height: AppSpacing.md),
                AppButton(
                  label: actionLabel,
                  isLoading: _permissionBusy,
                  onPressed: _permissionBusy
                      ? null
                      : () => _handlePermissionAction(context),
                ),
              ],
              const SizedBox(height: AppSpacing.xl),
              Text(l10n.snoozeDurationLabel, style: AppTypography.titleMd),
              const SizedBox(height: AppSpacing.xs),
              Text(l10n.snoozeDurationDescription, style: AppTypography.bodySm),
              const SizedBox(height: AppSpacing.md),
              AppDropdown<int>(
                value: snoozeMinutes,
                label: l10n.snoozeDurationLabel,
                enabled:
                    preferencesState is ReminderPreferencesLoaded &&
                    !preferencesState.isSaving,
                items: [
                  DropdownMenuItem(
                    value: 5,
                    child: Text(l10n.snoozeDuration5Minutes),
                  ),
                  DropdownMenuItem(
                    value: 10,
                    child: Text(l10n.snoozeDuration10Minutes),
                  ),
                  DropdownMenuItem(
                    value: 15,
                    child: Text(l10n.snoozeDuration15Minutes),
                  ),
                  DropdownMenuItem(
                    value: 30,
                    child: Text(l10n.snoozeDuration30Minutes),
                  ),
                  DropdownMenuItem(
                    value: 60,
                    child: Text(l10n.snoozeDuration60Minutes),
                  ),
                ],
                onChanged: (minutes) {
                  if (minutes != null) {
                    context.read<ReminderPreferencesBloc>().add(
                      ReminderPreferencesDurationChanged(minutes),
                    );
                  }
                },
              ),
            ],
          ),
        );
      },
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
