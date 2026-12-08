import 'package:equatable/equatable.dart';

import '../result/result.dart';

/// Base contract for all application UseCases.
abstract interface class UseCase<Output, Params> {
  Future<Result<Output>> call(Params params);
}

/// Marker parameter class for UseCases that require no input.
final class NoParams extends Equatable {
  const NoParams();

  @override
  List<Object?> get props => [];
}
