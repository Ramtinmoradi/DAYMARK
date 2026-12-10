import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../tasks/domain/usecases/complete_task.dart';
import '../../../tasks/domain/usecases/restore_task.dart';
import '../../domain/usecases/get_dashboard_summary.dart';
import '../../domain/usecases/mark_notifications_read.dart';
import 'dashboard_event.dart';
import 'dashboard_state.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  DashboardBloc({
    required this._getDashboardSummary,
    required this._completeTask,
    required this._restoreTask,
    required this._markNotificationsRead,
  }) : super(const DashboardInitial()) {
    on<DashboardLoadedEvent>(_onLoaded);
    on<DashboardTaskToggled>(_onTaskToggled);
    on<DashboardNotificationsMarkedRead>(_onNotificationsMarkedRead);
  }

  final GetDashboardSummary _getDashboardSummary;
  final CompleteTask _completeTask;
  final RestoreTask _restoreTask;
  final MarkNotificationsRead _markNotificationsRead;

  Future<void> _onLoaded(
    DashboardLoadedEvent event,
    Emitter<DashboardState> emit,
  ) async {
    if (state is DashboardInitial) {
      emit(const DashboardLoading());
    }
    final result = await _getDashboardSummary(
      GetDashboardSummaryParams(referenceDate: event.referenceDate),
    );
    result.fold(
      onFailure: (failure) => emit(DashboardError(failure.message)),
      onSuccess: (summary) => emit(DashboardLoaded(summary: summary)),
    );
  }

  Future<void> _onTaskToggled(
    DashboardTaskToggled event,
    Emitter<DashboardState> emit,
  ) async {
    final current = state;
    final opResult = event.isCompleted
        ? await _completeTask(CompleteTaskParams(taskId: event.taskId))
        : await _restoreTask(RestoreTaskParams(taskId: event.taskId));

    if (opResult.isFailure) {
      if (current is DashboardLoaded) {
        emit(current.copyWith(operationError: opResult.failureOrNull?.message));
      } else {
        emit(DashboardError(opResult.failureOrNull!.message));
      }
      return;
    }

    final refreshResult = await _getDashboardSummary(
      const GetDashboardSummaryParams(),
    );
    refreshResult.fold(
      onFailure: (failure) => emit(DashboardError(failure.message)),
      onSuccess: (summary) => emit(DashboardLoaded(summary: summary)),
    );
  }

  Future<void> _onNotificationsMarkedRead(
    DashboardNotificationsMarkedRead event,
    Emitter<DashboardState> emit,
  ) async {
    final current = state;
    final signature = current is DashboardLoaded
        ? current.summary.upcomingAlertSignature
        : '';
    final result = await _markNotificationsRead(
      MarkNotificationsReadParams(signature: signature),
    );
    if (result.isFailure) {
      if (current is DashboardLoaded) {
        emit(current.copyWith(operationError: result.failureOrNull?.message));
      }
      return;
    }

    final refreshResult = await _getDashboardSummary(
      const GetDashboardSummaryParams(),
    );
    refreshResult.fold(
      onFailure: (failure) => emit(DashboardError(failure.message)),
      onSuccess: (summary) => emit(DashboardLoaded(summary: summary)),
    );
  }
}
