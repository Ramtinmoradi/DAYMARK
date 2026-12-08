import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/user_profile.dart';
import '../repositories/profile_repository.dart';

class SaveUserDisplayNameParams extends Equatable {
  const SaveUserDisplayNameParams({required this.displayName});

  final String displayName;

  @override
  List<Object?> get props => [displayName];
}

class SaveUserDisplayName
    implements UseCase<UserProfile, SaveUserDisplayNameParams> {
  const SaveUserDisplayName(this._repository);

  final ProfileRepository _repository;

  @override
  Future<Result<UserProfile>> call(SaveUserDisplayNameParams params) async {
    final trimmed = params.displayName.trim();
    if (trimmed.isEmpty) {
      return const ResultFailure(ValidationFailure('Please enter your name.'));
    }
    return _repository.saveDisplayName(trimmed);
  }
}
