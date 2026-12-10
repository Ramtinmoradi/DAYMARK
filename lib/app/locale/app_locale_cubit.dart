import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../config/app_build_config.dart';
import '../../core/usecase/usecase.dart';
import '../../features/profile/domain/usecases/get_user_profile.dart';
import '../../features/profile/domain/usecases/save_app_language.dart';

class AppLocaleState extends Equatable {
  const AppLocaleState({required this.locale, this.errorMessage});

  final Locale locale;
  final String? errorMessage;

  String get languageCode => locale.languageCode;

  @override
  List<Object?> get props => [locale, errorMessage];
}

class AppLocaleCubit extends Cubit<AppLocaleState> {
  AppLocaleCubit({
    required this._getUserProfile,
    required this._saveAppLanguage,
    String? initialLanguageCode,
  }) : super(
         AppLocaleState(
           locale: Locale(
             AppBuildConfig.resolveDefaultLanguageCode(
               initialLanguageCode ?? AppBuildConfig.defaultLanguageCode,
             ),
           ),
         ),
       );

  final GetUserProfile _getUserProfile;
  final SaveAppLanguage _saveAppLanguage;

  Future<void> loadLocale() async {
    final result = await _getUserProfile(const NoParams());
    result.fold(
      onFailure: (failure) => emit(
        AppLocaleState(locale: state.locale, errorMessage: failure.message),
      ),
      onSuccess: (profile) =>
          emit(AppLocaleState(locale: Locale(profile.languageCode))),
    );
  }

  Future<bool> changeLanguage(String languageCode) async {
    final result = await _saveAppLanguage(
      SaveAppLanguageParams(languageCode: languageCode),
    );
    return result.fold(
      onFailure: (failure) {
        emit(
          AppLocaleState(locale: state.locale, errorMessage: failure.message),
        );
        return false;
      },
      onSuccess: (profile) {
        emit(AppLocaleState(locale: Locale(profile.languageCode)));
        return true;
      },
    );
  }
}
