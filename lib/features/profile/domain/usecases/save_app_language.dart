import 'package:equatable/equatable.dart';

import '../../../../config/app_build_config.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/user_profile.dart';
import '../repositories/profile_repository.dart';

class SaveAppLanguageParams extends Equatable {
  const SaveAppLanguageParams({required this.languageCode});

  final String languageCode;

  @override
  List<Object?> get props => [languageCode];
}

class SaveAppLanguage implements UseCase<UserProfile, SaveAppLanguageParams> {
  const SaveAppLanguage(this._repository);

  final ProfileRepository _repository;

  @override
  Future<Result<UserProfile>> call(SaveAppLanguageParams params) async {
    final normalized = params.languageCode.trim().toLowerCase();
    if (!AppBuildConfig.supportedLanguageCodes.contains(normalized)) {
      return const ResultFailure(
        ValidationFailure('Unsupported language code.'),
      );
    }
    return _repository.saveLanguageCode(normalized);
  }
}
