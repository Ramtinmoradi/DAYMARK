import 'package:equatable/equatable.dart';

import '../../domain/entities/user_profile.dart';

enum ProfileStatusCode {
  nameSaved,
}

sealed class ProfileState extends Equatable {
  const ProfileState();

  @override
  List<Object?> get props => [];
}

final class ProfileInitial extends ProfileState {
  const ProfileInitial();
}

final class ProfileLoading extends ProfileState {
  const ProfileLoading();
}

final class ProfileLoaded extends ProfileState {
  const ProfileLoaded({
    required this.profile,
    this.isSaving = false,
    this.validationError,
    this.statusMessage,
    this.statusCode,
    this.isErrorStatus = false,
    this.onboardingFinished = false,
  });

  final UserProfile profile;
  final bool isSaving;
  final String? validationError;
  final String? statusMessage;
  final ProfileStatusCode? statusCode;
  final bool isErrorStatus;
  final bool onboardingFinished;

  ProfileLoaded copyWith({
    UserProfile? profile,
    bool? isSaving,
    String? validationError,
    bool clearValidationError = false,
    String? statusMessage,
    bool clearStatusMessage = false,
    ProfileStatusCode? statusCode,
    bool clearStatusCode = false,
    bool? isErrorStatus,
    bool? onboardingFinished,
  }) {
    return ProfileLoaded(
      profile: profile ?? this.profile,
      isSaving: isSaving ?? this.isSaving,
      validationError: clearValidationError
          ? null
          : (validationError ?? this.validationError),
      statusMessage: clearStatusMessage
          ? null
          : (statusMessage ?? this.statusMessage),
      statusCode: clearStatusCode ? null : (statusCode ?? this.statusCode),
      isErrorStatus: isErrorStatus ?? this.isErrorStatus,
      onboardingFinished: onboardingFinished ?? this.onboardingFinished,
    );
  }

  @override
  List<Object?> get props => [
    profile,
    isSaving,
    validationError,
    statusMessage,
    statusCode,
    isErrorStatus,
    onboardingFinished,
  ];
}

final class ProfileError extends ProfileState {
  const ProfileError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
