// ignore_for_file: prefer_initializing_formals
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/failures.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../../projects/domain/entities/project.dart';
import '../../../../projects/domain/usecases/get_all_projects.dart';
import '../../../../reminders/domain/entities/reminder_schedule_result.dart';
import '../../../../reminders/domain/usecases/get_reminder_permission_status.dart';
import '../../../../reminders/domain/usecases/has_prompted_for_reminder_permissions.dart';
import '../../../../reminders/domain/usecases/request_reminder_permissions.dart';
import '../../../domain/entities/task.dart';
import '../../../domain/entities/task_mutation_outcome.dart';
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
    required GetReminderPermissionStatus getReminderPermissionStatus,
    required HasPromptedForReminderPermissions
    hasPromptedForReminderPermissions,
    required RequestReminderPermissions requestReminderPermissions,
  }) : _getReminderPermissionStatus = getReminderPermissionStatus,
       _hasPromptedForReminderPermissions = hasPromptedForReminderPermissions,
       _requestReminderPermissions = requestReminderPermissions,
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
  final GetReminderPermissionStatus _getReminderPermissionStatus;
  final HasPromptedForReminderPermissions _hasPromptedForReminderPermissions;
  final RequestReminderPermissions _requestReminderPermissions;

  Future<void> _requestPermissionIfNeeded(TaskEntity task) async {
    if (!task.reminderEnabled || task.isCompleted) {
      return;
    }
    final permissionResult = await _getReminderPermissionStatus(
      const NoParams(),
    );
    final isGranted = permissionResult.valueOrNull?.isGranted ?? false;
    final promptedResult = await _hasPromptedForReminderPermissions(
      const NoParams(),
    );
    if (!isGranted && !(promptedResult.valueOrNull ?? false)) {
      await _requestReminderPermissions(const NoParams());
    }
  }

  ReminderScheduleStatus? _reminderStatus(TaskMutationOutcome outcome) {
    if (outcome.reminderFailure != null) {
      return ReminderScheduleStatus.failed;
    }
    return outcome.reminderOutcome?.status;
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
        emit(
          current.copyWith(
            task: updated.requiredTask,
            statusMessage: updated.reminderFailure?.message,
            clearStatusMessage: updated.reminderFailure == null,
            statusCode: updated.requiredTask.isCompleted
                ? TaskDetailStatusCode.taskMarkedComplete
                : TaskDetailStatusCode.taskRestoredActive,
            isErrorStatus: updated.hasReminderFailure,
            reminderScheduleStatus: _reminderStatus(updated),
            clearReminderScheduleStatus: _reminderStatus(updated) == null,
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
        emit(
          current.copyWith(
            task: updated.requiredTask,
            statusMessage: updated.reminderFailure?.message,
            clearStatusMessage: updated.reminderFailure == null,
            statusCode: TaskDetailStatusCode.taskUpdated,
            isErrorStatus: updated.hasReminderFailure,
            reminderScheduleStatus: _reminderStatus(updated),
            clearReminderScheduleStatus: _reminderStatus(updated) == null,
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
      onSuccess: (outcome) => emit(
        current.copyWith(
          statusMessage: outcome.reminderFailure?.message,
          clearStatusMessage: outcome.reminderFailure == null,
          statusCode: TaskDetailStatusCode.taskDuplicated,
          isErrorStatus: outcome.hasReminderFailure,
          reminderScheduleStatus: _reminderStatus(outcome),
          clearReminderScheduleStatus: _reminderStatus(outcome) == null,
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
      onSuccess: (outcome) => emit(
        TaskDetailDeletedSuccess(
          reminderFailureMessage: outcome.reminderFailure?.message,
        ),
      ),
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
