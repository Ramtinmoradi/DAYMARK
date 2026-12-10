import 'exceptions.dart';
import 'failures.dart';

/// Maps low-level exceptions to domain [Failure] instances.
abstract final class ErrorMapper {
  static Failure mapExceptionToFailure(Object error) {
    if (error is Failure) {
      return error;
    }
    if (error is StorageInitializationException) {
      return StorageInitializationFailure(error.message);
    }
    if (error is CorruptedDataException) {
      return InvalidStoredDataFailure(error.message);
    }
    if (error is StorageException) {
      return StorageUnavailableFailure(error.message);
    }
    if (error is ValidationException) {
      return ValidationFailure(error.message);
    }
    if (error is BackupFileException) {
      return BackupFileFailure(error.message);
    }
    if (error is NotFoundException) {
      return UnknownFailure(error.message);
    }
    return UnknownFailure(error.toString());
  }
}
