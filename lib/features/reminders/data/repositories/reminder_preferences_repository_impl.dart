import '../../../../core/error/error_mapper.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../../../core/storage/local_storage.dart';
import '../../../../core/storage/storage_keys.dart';
import '../../domain/repositories/reminder_preferences_repository.dart';

class ReminderPreferencesRepositoryImpl
    implements ReminderPreferencesRepository {
  const ReminderPreferencesRepositoryImpl(this._storage);

  static const int defaultSnoozeDurationMinutes = 30;
  static const Set<int> supportedSnoozeDurations = {5, 10, 15, 30, 60};

  final LocalStorage _storage;

  @override
  Future<Result<int>> getSnoozeDurationMinutes() async {
    try {
      final saved = await _storage.readInt(
        StorageKeys.remindersBox,
        StorageKeys.snoozeDurationMinutesKey,
      );
      if (saved == null) return const Success(defaultSnoozeDurationMinutes);
      if (!supportedSnoozeDurations.contains(saved)) {
        return const ResultFailure(
          ValidationFailure(
            'Unsupported snooze duration.',
            code: 'unsupported_snooze_duration',
          ),
        );
      }
      return Success(saved);
    } catch (error) {
      return ResultFailure(ErrorMapper.mapExceptionToFailure(error));
    }
  }

  @override
  Future<Result<int>> saveSnoozeDurationMinutes(int minutes) async {
    if (!supportedSnoozeDurations.contains(minutes)) {
      return const ResultFailure(
        ValidationFailure(
          'Unsupported snooze duration.',
          code: 'unsupported_snooze_duration',
        ),
      );
    }
    try {
      await _storage.writeInt(
        StorageKeys.remindersBox,
        StorageKeys.snoozeDurationMinutesKey,
        minutes,
      );
      return Success(minutes);
    } catch (error) {
      return ResultFailure(ErrorMapper.mapExceptionToFailure(error));
    }
  }
}
