// ignore_for_file: prefer_initializing_formals
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../app/services/reminder_permission_coordinator.dart';
import '../../../../../core/error/failures.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../../projects/domain/entities/project.dart';
import '../../../../projects/domain/usecases/get_all_projects.dart';
import '../../../../reminders/domain/entities/reminder_schedule_result.dart';
import '../../../domain/usecases/create_task.dart';
import 'create_task_event.dart';
import 'create_task_state.dart';

class CreateTaskBloc extends Bloc<CreateTaskEvent, CreateTaskState> {
  CreateTaskBloc({
    required this._createTask,
    required this._getAllProjects,
    required ReminderPermissionCoordinator reminderPermissionCoordinator,
  }) : _reminderPermissionCoordinator = reminderPermissionCoordinator,
       super(const CreateTaskState()) {
    on<CreateTaskInitialized>(_onInitialized);
    on<CreateTaskSubmitted>(_onSubmitted);
  }

  final CreateTask _createTask;
  final GetAllProjects _getAllProjects;
  final ReminderPermissionCoordinator _reminderPermissionCoordinator;

  Future<void> _onInitialized(
    CreateTaskInitialized event,
    Emitter<CreateTaskState> emit,
  ) async {
    emit(state.copyWith(status: CreateTaskStatus.loadingProjects));
    final projectsResult = await _getAllProjects(const NoParams());
    final projects = projectsResult.isSuccess
        ? projectsResult.valueOrNull!.projects.map((p) => p.project).toList()
        : <ProjectEntity>[];

    emit(
      state.copyWith(
        status: CreateTaskStatus.ready,
        projects: projects,
        clearValidationError: true,
        clearErrorMessage: true,
        clearReminderScheduleStatus: true,
      ),
    );
  }

  Future<void> _onSubmitted(
    CreateTaskSubmitted event,
    Emitter<CreateTaskState> emit,
  ) async {
    emit(
      state.copyWith(
        status: CreateTaskStatus.submitting,
        clearValidationError: true,
        clearErrorMessage: true,
        clearReminderScheduleStatus: true,
      ),
    );

    if (event.reminderEnabled) {
      await _reminderPermissionCoordinator.ensureForReminder(
        reminderEnabled: event.reminderEnabled,
      );
    }

    final result = await _createTask(
      CreateTaskParams(
        title: event.title,
        description: event.description,
        projectId: event.projectId,
        priority: event.priority,
        dueDate: event.dueDate,
        dueTime: event.dueTime,
        reminderEnabled: event.reminderEnabled,
        reminderOffsetMinutes: event.reminderOffsetMinutes,
      ),
    );

    await result.fold<Future<void>>(
      onFailure: (failure) async {
        if (failure is ValidationFailure) {
          emit(
            state.copyWith(
              status: CreateTaskStatus.ready,
              validationError: failure.message,
            ),
          );
        } else {
          emit(
            state.copyWith(
              status: CreateTaskStatus.failure,
              errorMessage: failure.message,
            ),
          );
        }
      },
      onSuccess: (created) async {
        emit(
          state.copyWith(
            status: CreateTaskStatus.success,
            createdTask: created.task,
            reminderScheduleStatus: created.reminderFailure != null
                ? ReminderScheduleStatus.failed
                : created.reminderOutcome?.status,
            errorMessage: created.reminderFailure?.message,
            clearValidationError: true,
            clearErrorMessage: created.reminderFailure == null,
          ),
        );
      },
    );
  }
}
