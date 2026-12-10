/// Exceptions thrown by the data layer before being mapped to [Failure].
sealed class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

final class StorageException extends AppException {
  const StorageException([super.message = 'Local storage operation failed.']);
}

final class StorageInitializationException extends AppException {
  const StorageInitializationException([
    super.message = 'Local storage initialization failed.',
  ]);
}

final class CorruptedDataException extends AppException {
  const CorruptedDataException([super.message = 'Stored data is corrupted.']);
}

final class NotFoundException extends AppException {
  const NotFoundException([
    super.message = 'Requested resource was not found.',
  ]);
}

final class ValidationException extends AppException {
  const ValidationException(super.message);
}

final class BackupFileException extends AppException {
  const BackupFileException(super.message);
}
