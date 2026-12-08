import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/profile_repository.dart';

class SkipProfileOnboarding implements UseCase<void, NoParams> {
  const SkipProfileOnboarding(this._repository);

  final ProfileRepository _repository;

  @override
  Future<Result<void>> call(NoParams params) {
    return _repository.skipOnboarding();
  }
}
