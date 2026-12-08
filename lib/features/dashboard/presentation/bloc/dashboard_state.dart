import 'package:equatable/equatable.dart';

import '../../domain/entities/dashboard_summary.dart';

sealed class DashboardState extends Equatable {
  const DashboardState();

  @override
  List<Object?> get props => [];
}

final class DashboardInitial extends DashboardState {
  const DashboardInitial();
}

final class DashboardLoading extends DashboardState {
  const DashboardLoading();
}

final class DashboardLoaded extends DashboardState {
  const DashboardLoaded({
    required this.summary,
    this.operationError,
  });

  final DashboardSummary summary;
  final String? operationError;

  DashboardLoaded copyWith({
    DashboardSummary? summary,
    String? operationError,
    bool clearOperationError = false,
  }) {
    return DashboardLoaded(
      summary: summary ?? this.summary,
      operationError:
          clearOperationError ? null : (operationError ?? this.operationError),
    );
  }

  @override
  List<Object?> get props => [summary, operationError];
}

final class DashboardError extends DashboardState {
  const DashboardError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
