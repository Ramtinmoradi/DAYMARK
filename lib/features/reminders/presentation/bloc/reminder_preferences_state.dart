import 'package:equatable/equatable.dart';

sealed class ReminderPreferencesState extends Equatable {
  const ReminderPreferencesState();

  @override
  List<Object?> get props => [];
}

final class ReminderPreferencesInitial extends ReminderPreferencesState {
  const ReminderPreferencesInitial();
}

final class ReminderPreferencesLoading extends ReminderPreferencesState {
  const ReminderPreferencesLoading();
}

final class ReminderPreferencesLoaded extends ReminderPreferencesState {
  const ReminderPreferencesLoaded({
    required this.snoozeDurationMinutes,
    this.isSaving = false,
    this.errorMessage,
    this.didSave = false,
  });

  final int snoozeDurationMinutes;
  final bool isSaving;
  final String? errorMessage;
  final bool didSave;

  ReminderPreferencesLoaded copyWith({
    int? snoozeDurationMinutes,
    bool? isSaving,
    String? errorMessage,
    bool clearErrorMessage = false,
    bool? didSave,
  }) {
    return ReminderPreferencesLoaded(
      snoozeDurationMinutes:
          snoozeDurationMinutes ?? this.snoozeDurationMinutes,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: clearErrorMessage
          ? null
          : (errorMessage ?? this.errorMessage),
      didSave: didSave ?? this.didSave,
    );
  }

  @override
  List<Object?> get props => [
    snoozeDurationMinutes,
    isSaving,
    errorMessage,
    didSave,
  ];
}

final class ReminderPreferencesError extends ReminderPreferencesState {
  const ReminderPreferencesError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
