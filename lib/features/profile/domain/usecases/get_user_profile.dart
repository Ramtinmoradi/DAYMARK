import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/user_profile.dart';
import '../repositories/profile_repository.dart';

class GetUserProfile implements UseCase<UserProfile, NoParams> {
  const GetUserProfile(this._repository);

  final ProfileRepository _repository;

  @override
  Future<Result<UserProfile>> call(NoParams params) {
    return _repository.getProfile();
  }
}
