import 'package:equatable/equatable.dart';

/// Base class for all domain and application failures.
sealed class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

final class StorageUnavailableFailure extends Failure {
  const StorageUnavailableFailure([
    super.message =
        'Unable to access local storage. Storage may be unavailable.',
  ]);
}

final class StorageInitializationFailure extends Failure {
  const StorageInitializationFailure([
    super.message = 'Failed to initialize local storage.',
  ]);
}

final class InvalidStoredDataFailure extends Failure {
  const InvalidStoredDataFailure([
    super.message = 'Stored data is corrupted. Showing default preview without overwriting saved data.',
  ]);
}

final class TaskNotFoundFailure extends Failure {
  const TaskNotFoundFailure([
    super.message =
        'The requested task could not be found or may have been deleted.',
  ]);
}

final class ProjectNotFoundFailure extends Failure {
  const ProjectNotFoundFailure([
    super.message = 'The requested project could not be found.',
  ]);
}

final class ValidationFailure extends Failure {
  const ValidationFailure(super.message, {this.code});

  final String? code;

  @override
  List<Object?> get props => [message, code];
}

final class DuplicateOperationFailure extends Failure {
  const DuplicateOperationFailure([
    super.message = 'This operation has already been performed or conflicts with existing data.',
  ]);
}

final class ProjectDeletionFailure extends Failure {
  const ProjectDeletionFailure([
    super.message = 'Unable to delete project and reassign its tasks.',
  ]);
}

final class ReminderFailure extends Failure {
  const ReminderFailure([
    super.message = 'Unable to schedule or update local reminder.',
  ]);
}

final class BackupValidationFailure extends Failure {
  const BackupValidationFailure(super.message, {this.code});

  final String? code;

  @override
  List<Object?> get props => [message, code];
}

final class BackupRestoreFailure extends Failure {
  const BackupRestoreFailure({
    required this.originalMessage,
    required this.rollbackMessage,
  }) : super(
         'Backup restore failed: $originalMessage '
         'Rollback also failed: $rollbackMessage',
       );

  final String originalMessage;
  final String rollbackMessage;

  @override
  List<Object?> get props => [originalMessage, rollbackMessage];
}

final class BackupFileFailure extends Failure {
  const BackupFileFailure(super.message, {this.code});

  final String? code;

  @override
  List<Object?> get props => [message, code];
}

final class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'An unexpected error occurred.']);
}
