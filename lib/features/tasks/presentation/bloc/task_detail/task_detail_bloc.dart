// ignore_for_file: prefer_initializing_formals
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/failures.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../../projects/domain/entities/project.dart';
import '../../../../projects/domain/usecases/get_all_projects.dart';
import '../../../../reminders/domain/entities/reminder_schedule_result.dart';
import '../../../../reminders/domain/repositories/reminder_repository.dart';
import '../../../../reminders/domain/services/reminder_time_calculator.dart';
import '../../../domain/entities/task.dart';
import '../../../domain/usecases/add_subtask.dart';
import '../../../domain/usecases/complete_task.dart';
import '../../../domain/usecases/delete_subtask.dart';
import '../../../domain/usecases/delete_task.dart';
import '../../../domain/usecases/duplicate_task.dart';
import '../../../domain/usecases/get_task_by_id.dart';
import '../../../domain/usecases/restore_task.dart';
import '../../../domain/usecases/update_subtask.dart';
import '../../../domain/usecases/update_task.dart';
import 'task_detail_event.dart';
import 'task_detail_state.dart';

class TaskDetailBloc extends Bloc<TaskDetailEvent, TaskDetailState> {
  TaskDetailBloc({
    required this._getTaskById,
    required this._updateTask,
    required this._deleteTask,
    required this._completeTask,
    required this._restoreTask,
    required this._duplicateTask,
    required this._addSubtask,
    required this._updateSubtask,
    required this._deleteSubtask,
    required this._getAllProjects,
    ReminderRepository? reminderRepository,
  }) : _reminderRepository = reminderRepository,
       super(const TaskDetailInitial()) {
    on<TaskDetailLoadedEvent>(_onLoaded);
    on<TaskDetailCompletionToggled>(_onCompletionToggled);
    on<TaskDetailUpdated>(_onUpdated);
    on<TaskDetailDuplicated>(_onDuplicated);
    on<TaskDetailDeleted>(_onDeleted);
    on<TaskDetailSubtaskAdded>(_onSubtaskAdded);
    on<TaskDetailSubtaskToggled>(_onSubtaskToggled);
    on<TaskDetailSubtaskDeleted>(_onSubtaskDeleted);
  }

  final GetTaskById _getTaskById;
  final UpdateTask _updateTask;
  final DeleteTask _deleteTask;
  final CompleteTask _completeTask;
  final RestoreTask _restoreTask;
  final DuplicateTask _duplicateTask;
  final AddSubtask _addSubtask;
  final UpdateSubtask _updateSubtask;
  final DeleteSubtask _deleteSubtask;
  final GetAllProjects _getAllProjects;
  final ReminderRepository? _reminderRepository;

  Future<ReminderScheduleStatus?> _evaluateReminderStatus(
    TaskEntity task,
  ) async {
    if (!task.reminderEnabled || task.isCompleted || _reminderRepository == null) {
      return null;
    }
    final calc = ReminderTimeCalculator.calculate(task);
    if (!calc.isEligible) {
      return switch (calc.failureReason!) {
        ReminderCalculationFailureReason.inPast =>
          ReminderScheduleStatus.skippedPast,
        ReminderCalculationFailureReason.invalidDueTime =>
          ReminderScheduleStatus.skippedInvalidTime,
        _ => ReminderScheduleStatus.disabled,
      };
    }
    final perm = await _reminderRepository.getPermissionStatus();
    final info = perm.valueOrNull;
    if (info != null && !info.isGranted && info.state.name != 'unsupported') {
      return ReminderScheduleStatus.permissionDenied;
    }
    return ReminderScheduleStatus.scheduled;
  }

  Future<void> _requestPermissionIfNeeded(TaskEntity task) async {
    if (!task.reminderEnabled || task.isCompleted || _reminderRepository == null) {
      return;
    }
    final perm = await _reminderRepository.getPermissionStatus();
    final isGranted = perm.valueOrNull?.isGranted ?? false;
    final prompted = await _reminderRepository.hasPromptedForPermission();
    if (!isGranted && !(prompted.valueOrNull ?? false)) {
      await _reminderRepository.requestPermissions();
    }
  }

  Future<void> _onLoaded(
    TaskDetailLoadedEvent event,
    Emitter<TaskDetailState> emit,
  ) async {
    emit(const TaskDetailLoading());

    final taskResult = await _getTaskById(
      GetTaskByIdParams(taskId: event.taskId),
    );
    final projectsResult = await _getAllProjects(const NoParams());
    final projects = projectsResult.isSuccess
        ? projectsResult.valueOrNull!.projects.map((p) => p.project).toList()
        : <ProjectEntity>[];

    taskResult.fold(
      onFailure: (failure) {
        if (failure is TaskNotFoundFailure) {
          emit(TaskDetailNotFound(failure.message));
        } else {
          emit(TaskDetailError(failure.message));
        }
      },
      onSuccess: (task) =>
          emit(TaskDetailLoaded(task: task, projects: projects)),
    );
  }

  Future<void> _onCompletionToggled(
    TaskDetailCompletionToggled event,
    Emitter<TaskDetailState> emit,
  ) async {
    final current = state;
    if (current is! TaskDetailLoaded) return;

    final wasCompleted = current.task.isCompleted;
    if (wasCompleted) {
      await _requestPermissionIfNeeded(current.task);
    }

    final result = wasCompleted
        ? await _restoreTask(RestoreTaskParams(taskId: current.task.id))
        : await _completeTask(CompleteTaskParams(taskId: current.task.id));

    await result.fold<Future<void>>(
      onFailure: (failure) async => emit(
        current.copyWith(
          statusMessage: failure.message,
          clearStatusCode: true,
          isErrorStatus: true,
          clearReminderScheduleStatus: true,
        ),
      ),
      onSuccess: (updated) async {
        final remStatus = await _evaluateReminderStatus(updated);
        emit(
          current.copyWith(
            task: updated,
            clearStatusMessage: true,
            statusCode: updated.isCompleted
                ? TaskDetailStatusCode.taskMarkedComplete
                : TaskDetailStatusCode.taskRestoredActive,
            isErrorStatus: false,
            reminderScheduleStatus: remStatus,
            clearReminderScheduleStatus: remStatus == null,
          ),
        );
      },
    );
  }

  Future<void> _onUpdated(
    TaskDetailUpdated event,
    Emitter<TaskDetailState> emit,
  ) async {
    final current = state;
    if (current is! TaskDetailLoaded) return;

    await _requestPermissionIfNeeded(event.task);
    final result = await _updateTask(UpdateTaskParams(task: event.task));
    await result.fold<Future<void>>(
      onFailure: (failure) async => emit(
        current.copyWith(
          statusMessage: failure.message,
          clearStatusCode: true,
          isErrorStatus: true,
          clearReminderScheduleStatus: true,
        ),
      ),
      onSuccess: (updated) async {
        final remStatus = await _evaluateReminderStatus(updated);
        emit(
          current.copyWith(
            task: updated,
            clearStatusMessage: true,
            statusCode: TaskDetailStatusCode.taskUpdated,
            isErrorStatus: false,
            reminderScheduleStatus: remStatus,
            clearReminderScheduleStatus: remStatus == null,
          ),
        );
      },
    );
  }

  Future<void> _onDuplicated(
    TaskDetailDuplicated event,
    Emitter<TaskDetailState> emit,
  ) async {
    final current = state;
    if (current is! TaskDetailLoaded) return;

    final result = await _duplicateTask(
      DuplicateTaskParams(taskId: current.task.id),
    );
    result.fold(
      onFailure: (failure) => emit(
        current.copyWith(
          statusMessage: failure.message,
          clearStatusCode: true,
          isErrorStatus: true,
          clearReminderScheduleStatus: true,
        ),
      ),
      onSuccess: (_) => emit(
        current.copyWith(
          clearStatusMessage: true,
          statusCode: TaskDetailStatusCode.taskDuplicated,
          isErrorStatus: false,
          clearReminderScheduleStatus: true,
        ),
      ),
    );
  }

  Future<void> _onDeleted(
    TaskDetailDeleted event,
    Emitter<TaskDetailState> emit,
  ) async {
    final current = state;
    if (current is! TaskDetailLoaded) return;

    final result = await _deleteTask(DeleteTaskParams(taskId: current.task.id));
    result.fold(
      onFailure: (failure) => emit(
        current.copyWith(
          statusMessage: failure.message,
          clearStatusCode: true,
          isErrorStatus: true,
        ),
      ),
      onSuccess: (_) => emit(const TaskDetailDeletedSuccess()),
    );
  }

  Future<void> _onSubtaskAdded(
    TaskDetailSubtaskAdded event,
    Emitter<TaskDetailState> emit,
  ) async {
    final current = state;
    if (current is! TaskDetailLoaded) return;

    final result = await _addSubtask(
      AddSubtaskParams(taskId: current.task.id, title: event.title),
    );
    result.fold(
      onFailure: (failure) => emit(
        current.copyWith(
          statusMessage: failure.message,
          clearStatusCode: true,
          isErrorStatus: true,
        ),
      ),
      onSuccess: (updated) => emit(
        current.copyWith(
          task: updated,
          clearStatusMessage: true,
          statusCode: TaskDetailStatusCode.subtaskAdded,
          isErrorStatus: false,
          clearReminderScheduleStatus: true,
        ),
      ),
    );
  }

  Future<void> _onSubtaskToggled(
    TaskDetailSubtaskToggled event,
    Emitter<TaskDetailState> emit,
  ) async {
    final current = state;
    if (current is! TaskDetailLoaded) return;

    final result = await _updateSubtask(
      UpdateSubtaskParams(
        taskId: current.task.id,
        subtaskId: event.subtaskId,
        isDone: event.isDone,
      ),
    );
    result.fold(
      onFailure: (failure) => emit(
        current.copyWith(
          statusMessage: failure.message,
          clearStatusCode: true,
          isErrorStatus: true,
        ),
      ),
      onSuccess: (updated) => emit(
        current.copyWith(
          task: updated,
          clearStatusMessage: true,
          clearStatusCode: true,
          isErrorStatus: false,
          clearReminderScheduleStatus: true,
        ),
      ),
    );
  }

  Future<void> _onSubtaskDeleted(
    TaskDetailSubtaskDeleted event,
    Emitter<TaskDetailState> emit,
  ) async {
    final current = state;
    if (current is! TaskDetailLoaded) return;

    final result = await _deleteSubtask(
      DeleteSubtaskParams(taskId: current.task.id, subtaskId: event.subtaskId),
    );
    result.fold(
      onFailure: (failure) => emit(
        current.copyWith(
          statusMessage: failure.message,
          clearStatusCode: true,
          isErrorStatus: true,
        ),
      ),
      onSuccess: (updated) => emit(
        current.copyWith(
          task: updated,
          clearStatusMessage: true,
          clearStatusCode: true,
          isErrorStatus: false,
          clearReminderScheduleStatus: true,
        ),
      ),
    );
  }
}
