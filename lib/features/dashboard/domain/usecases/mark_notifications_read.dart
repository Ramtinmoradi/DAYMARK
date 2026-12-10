import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/dashboard_repository.dart';

class MarkNotificationsReadParams extends Equatable {
  const MarkNotificationsReadParams({this.signature = ''});

  final String signature;

  @override
  List<Object?> get props => [signature];
}

class MarkNotificationsRead
    implements UseCase<void, MarkNotificationsReadParams> {
  const MarkNotificationsRead(this._repository);

  final DashboardRepository _repository;

  @override
  Future<Result<void>> call(MarkNotificationsReadParams params) {
    return _repository.saveAcknowledgedUpcomingSignature(params.signature);
  }
}
