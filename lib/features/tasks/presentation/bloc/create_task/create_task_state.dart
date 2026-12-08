import 'package:equatable/equatable.dart';

import '../../../../projects/domain/entities/project.dart';
import '../../../domain/entities/task.dart';

enum CreateTaskStatus { initial, loadingProjects, ready, submitting, success, failure }

class CreateTaskState extends Equatable {
  const CreateTaskState({
    this.status = CreateTaskStatus.initial,
    this.projects = const [],
    this.createdTask,
    this.validationError,
    this.errorMessage,
  });

  final CreateTaskStatus status;
  final List<ProjectEntity> projects;
  final TaskEntity? createdTask;
  final String? validationError;
  final String? errorMessage;

  CreateTaskState copyWith({
    CreateTaskStatus? status,
    List<ProjectEntity>? projects,
    TaskEntity? createdTask,
    String? validationError,
    bool clearValidationError = false,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) {
    return CreateTaskState(
      status: status ?? this.status,
      projects: projects ?? this.projects,
      createdTask: createdTask ?? this.createdTask,
      validationError: clearValidationError
          ? null
          : (validationError ?? this.validationError),
      errorMessage:
          clearErrorMessage ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        status,
        projects,
        createdTask,
        validationError,
        errorMessage,
      ];
}
