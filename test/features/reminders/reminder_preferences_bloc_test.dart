import 'package:bloc_test/bloc_test.dart';
import 'package:daymark/core/result/result.dart';
import 'package:daymark/core/usecase/usecase.dart';
import 'package:daymark/features/reminders/domain/usecases/get_snooze_duration.dart';
import 'package:daymark/features/reminders/domain/usecases/save_snooze_duration.dart';
import 'package:daymark/features/reminders/presentation/bloc/reminder_preferences_bloc.dart';
import 'package:daymark/features/reminders/presentation/bloc/reminder_preferences_event.dart';
import 'package:daymark/features/reminders/presentation/bloc/reminder_preferences_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetSnoozeDuration extends Mock implements GetSnoozeDuration {}

class _MockSaveSnoozeDuration extends Mock implements SaveSnoozeDuration {}

void main() {
  late _MockGetSnoozeDuration getSnoozeDuration;
  late _MockSaveSnoozeDuration saveSnoozeDuration;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const SaveSnoozeDurationParams(30));
  });

  setUp(() {
    getSnoozeDuration = _MockGetSnoozeDuration();
    saveSnoozeDuration = _MockSaveSnoozeDuration();
  });

  blocTest<ReminderPreferencesBloc, ReminderPreferencesState>(
    'loads and saves the configured snooze duration',
    build: () {
      when(() => getSnoozeDuration(any()))
          .thenAnswer((_) async => const Success(30));
      when(() => saveSnoozeDuration(any()))
          .thenAnswer((_) async => const Success(15));
      return ReminderPreferencesBloc(
        getSnoozeDuration: getSnoozeDuration,
        saveSnoozeDuration: saveSnoozeDuration,
      );
    },
    act: (bloc) async {
      bloc.add(const ReminderPreferencesLoadRequested());
      await Future<void>.delayed(Duration.zero);
      bloc.add(const ReminderPreferencesDurationChanged(15));
    },
    expect: () => [
      const ReminderPreferencesLoading(),
      const ReminderPreferencesLoaded(snoozeDurationMinutes: 30),
      isA<ReminderPreferencesLoaded>().having(
        (state) => state.isSaving,
        'isSaving',
        true,
      ),
      const ReminderPreferencesLoaded(snoozeDurationMinutes: 15, didSave: true),
    ],
  );
}
