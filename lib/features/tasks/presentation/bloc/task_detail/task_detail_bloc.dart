import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/failures.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../../projects/domain/entities/project.dart';
import '../../../../projects/domain/usecases/get_all_projects.dart';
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
  })  : super(const TaskDetailInitial()) {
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

  Future<void> _onLoaded(
    TaskDetailLoadedEvent event,
    Emitter<TaskDetailState> emit,
  ) async {
    emit(const TaskDetailLoading());

    final taskResult =
        await _getTaskById(GetTaskByIdParams(taskId: event.taskId));
    final projectsResult = await _getAllProjects(const NoParams());
    final projects = projectsResult.isSuccess
        ? projectsResult.valueOrNull!.projects
            .map((p) => p.project)
            .toList()
        : <ProjectEntity>[];

    taskResult.fold(
      onFailure: (failure) {
        if (failure is TaskNotFoundFailure) {
          emit(TaskDetailNotFound(failure.message));
        } else {
          emit(TaskDetailError(failure.message));
        }
      },
      onSuccess: (task) => emit(
        TaskDetailLoaded(task: task, projects: projects),
      ),
    );
  }

  Future<void> _onCompletionToggled(
    TaskDetailCompletionToggled event,
    Emitter<TaskDetailState> emit,
  ) async {
    final current = state;
    if (current is! TaskDetailLoaded) return;

    final wasCompleted = current.task.isCompleted;
    final result = wasCompleted
        ? await _restoreTask(RestoreTaskParams(taskId: current.task.id))
        : await _completeTask(CompleteTaskParams(taskId: current.task.id));

    result.fold(
      onFailure: (failure) => emit(
        current.copyWith(
          statusMessage: failure.message,
          isErrorStatus: true,
        ),
      ),
      onSuccess: (updated) => emit(
        current.copyWith(
          task: updated,
          statusMessage: updated.isCompleted
              ? 'Task marked complete'
              : 'Task restored to active',
          isErrorStatus: false,
        ),
      ),
    );
  }

  Future<void> _onUpdated(
    TaskDetailUpdated event,
    Emitter<TaskDetailState> emit,
  ) async {
    final current = state;
    if (current is! TaskDetailLoaded) return;

    final result = await _updateTask(UpdateTaskParams(task: event.task));
    result.fold(
      onFailure: (failure) => emit(
        current.copyWith(
          statusMessage: failure.message,
          isErrorStatus: true,
        ),
      ),
      onSuccess: (updated) => emit(
        current.copyWith(
          task: updated,
          statusMessage: 'Task updated',
          isErrorStatus: false,
        ),
      ),
    );
  }

  Future<void> _onDuplicated(
    TaskDetailDuplicated event,
    Emitter<TaskDetailState> emit,
  ) async {
    final current = state;
    if (current is! TaskDetailLoaded) return;

    final result =
        await _duplicateTask(DuplicateTaskParams(taskId: current.task.id));
    result.fold(
      onFailure: (failure) => emit(
        current.copyWith(
          statusMessage: failure.message,
          isErrorStatus: true,
        ),
      ),
      onSuccess: (_) => emit(
        current.copyWith(
          statusMessage: 'Task duplicated',
          isErrorStatus: false,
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
          isErrorStatus: true,
        ),
      ),
      onSuccess: (updated) => emit(
        current.copyWith(
          task: updated,
          statusMessage: 'Subtask added',
          isErrorStatus: false,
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
          isErrorStatus: true,
        ),
      ),
      onSuccess: (updated) => emit(
        current.copyWith(
          task: updated,
          clearStatusMessage: true,
          isErrorStatus: false,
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
      DeleteSubtaskParams(
        taskId: current.task.id,
        subtaskId: event.subtaskId,
      ),
    );
    result.fold(
      onFailure: (failure) => emit(
        current.copyWith(
          statusMessage: failure.message,
          isErrorStatus: true,
        ),
      ),
      onSuccess: (updated) => emit(
        current.copyWith(
          task: updated,
          clearStatusMessage: true,
          isErrorStatus: false,
        ),
      ),
    );
  }
}
