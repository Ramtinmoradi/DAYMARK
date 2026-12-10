import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecase/usecase.dart';
import '../../domain/usecases/get_snooze_duration.dart';
import '../../domain/usecases/save_snooze_duration.dart';
import 'reminder_preferences_event.dart';
import 'reminder_preferences_state.dart';

class ReminderPreferencesBloc
    extends Bloc<ReminderPreferencesEvent, ReminderPreferencesState> {
  ReminderPreferencesBloc({
    required this._getSnoozeDuration,
    required this._saveSnoozeDuration,
  }) : super(const ReminderPreferencesInitial()) {
    on<ReminderPreferencesLoadRequested>(_onLoaded);
    on<ReminderPreferencesDurationChanged>(_onDurationChanged);
  }

  final GetSnoozeDuration _getSnoozeDuration;
  final SaveSnoozeDuration _saveSnoozeDuration;

  Future<void> _onLoaded(
    ReminderPreferencesLoadRequested event,
    Emitter<ReminderPreferencesState> emit,
  ) async {
    emit(const ReminderPreferencesLoading());
    final result = await _getSnoozeDuration(const NoParams());
    result.fold(
      onFailure: (failure) => emit(ReminderPreferencesError(failure.message)),
      onSuccess: (minutes) =>
          emit(ReminderPreferencesLoaded(snoozeDurationMinutes: minutes)),
    );
  }

  Future<void> _onDurationChanged(
    ReminderPreferencesDurationChanged event,
    Emitter<ReminderPreferencesState> emit,
  ) async {
    final current = state;
    if (current is! ReminderPreferencesLoaded || current.isSaving) return;
    emit(current.copyWith(isSaving: true, clearErrorMessage: true));
    final result = await _saveSnoozeDuration(
      SaveSnoozeDurationParams(event.minutes),
    );
    result.fold(
      onFailure: (failure) => emit(
        current.copyWith(
          isSaving: false,
          errorMessage: failure.message,
          didSave: false,
        ),
      ),
      onSuccess: (minutes) => emit(
        ReminderPreferencesLoaded(
          snoozeDurationMinutes: minutes,
          isSaving: false,
          didSave: true,
        ),
      ),
    );
  }
}
