import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/error_mapper.dart';
import '../../../tasks/domain/entities/task.dart';
import '../../../tasks/domain/usecases/complete_task.dart';
import '../../../tasks/domain/usecases/restore_task.dart';
import '../../../tasks/domain/usecases/watch_all_tasks.dart';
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
    required WatchAllTasks watchAllTasks,
  }) : super(const DashboardInitial()) {
    on<DashboardLoadedEvent>(_onLoaded);
    on<DashboardTaskToggled>(_onTaskToggled);
    on<DashboardNotificationsMarkedRead>(_onNotificationsMarkedRead);
    on<DashboardTasksChanged>(_onTasksChanged);
    on<DashboardRefreshFailed>(_onRefreshFailed);
    _taskSubscription = watchAllTasks().listen(
      (tasks) => add(DashboardTasksChanged(tasks)),
      onError: (Object error, StackTrace stackTrace) {
        add(
          DashboardRefreshFailed(
            ErrorMapper.mapExceptionToFailure(error).message,
          ),
        );
      },
    );
  }

  final GetDashboardSummary _getDashboardSummary;
  final CompleteTask _completeTask;
  final RestoreTask _restoreTask;
  final MarkNotificationsRead _markNotificationsRead;
  late final StreamSubscription<List<TaskEntity>> _taskSubscription;
  int _summaryRevision = 0;

  Future<void> _onLoaded(
    DashboardLoadedEvent event,
    Emitter<DashboardState> emit,
  ) async {
    if (state is DashboardInitial) {
      emit(const DashboardLoading());
    }
    await _refreshSummary(emit, referenceDate: event.referenceDate);
  }

  Future<void> _onTasksChanged(
    DashboardTasksChanged event,
    Emitter<DashboardState> emit,
  ) async {
    await _refreshSummary(emit, tasks: event.tasks);
  }

  Future<void> _refreshSummary(
    Emitter<DashboardState> emit, {
    DateTime? referenceDate,
    List<TaskEntity>? tasks,
  }) async {
    final revision = ++_summaryRevision;
    final result = await _getDashboardSummary(
      GetDashboardSummaryParams(referenceDate: referenceDate, tasks: tasks),
    );
    if (revision != _summaryRevision) return;
    result.fold(
      onFailure: (failure) => emit(DashboardError(failure.message)),
      onSuccess: (summary) => emit(DashboardLoaded(summary: summary)),
    );
  }

  void _onRefreshFailed(
    DashboardRefreshFailed event,
    Emitter<DashboardState> emit,
  ) {
    final current = state;
    if (current is DashboardLoaded) {
      emit(current.copyWith(operationError: event.message));
    } else {
      emit(DashboardError(event.message));
    }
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

    await _refreshSummary(emit);
  }

  @override
  Future<void> close() async {
    await _taskSubscription.cancel();
    return super.close();
  }
}
