import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/usecases/get_user_profile.dart';
import '../../domain/usecases/save_user_display_name.dart';
import '../../domain/usecases/skip_profile_onboarding.dart';
import 'profile_event.dart';
import 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  ProfileBloc({
    required this._getUserProfile,
    required this._saveUserDisplayName,
    required this._skipProfileOnboarding,
  }) : super(const ProfileInitial()) {
    on<ProfileLoadedEvent>(_onLoaded);
    on<ProfileNameSubmitted>(_onNameSubmitted);
    on<ProfileOnboardingSkipped>(_onOnboardingSkipped);
  }

  final GetUserProfile _getUserProfile;
  final SaveUserDisplayName _saveUserDisplayName;
  final SkipProfileOnboarding _skipProfileOnboarding;

  Future<void> _onLoaded(
    ProfileLoadedEvent event,
    Emitter<ProfileState> emit,
  ) async {
    if (state is ProfileInitial) {
      emit(const ProfileLoading());
    }
    final result = await _getUserProfile(const NoParams());
    result.fold(
      onFailure: (failure) => emit(ProfileError(failure.message)),
      onSuccess: (profile) => emit(ProfileLoaded(profile: profile)),
    );
  }

  Future<void> _onNameSubmitted(
    ProfileNameSubmitted event,
    Emitter<ProfileState> emit,
  ) async {
    final current = state;
    final currentProfile = current is ProfileLoaded
        ? current.profile
        : const UserProfile(displayName: null, hasCompletedOnboarding: false);

    emit(ProfileLoaded(profile: currentProfile, isSaving: true));

    final result = await _saveUserDisplayName(
      SaveUserDisplayNameParams(displayName: event.name),
    );

    result.fold(
      onFailure: (failure) {
        if (failure is ValidationFailure) {
          emit(
            ProfileLoaded(
              profile: currentProfile,
              isSaving: false,
              validationError: failure.message,
            ),
          );
        } else {
          emit(
            ProfileLoaded(
              profile: currentProfile,
              isSaving: false,
              statusMessage: failure.message,
              isErrorStatus: true,
            ),
          );
        }
      },
      onSuccess: (updatedProfile) => emit(
        ProfileLoaded(
          profile: updatedProfile,
          isSaving: false,
          statusCode: ProfileStatusCode.nameSaved,
          onboardingFinished: true,
        ),
      ),
    );
  }

  Future<void> _onOnboardingSkipped(
    ProfileOnboardingSkipped event,
    Emitter<ProfileState> emit,
  ) async {
    final current = state;
    final currentProfile = current is ProfileLoaded
        ? current.profile
        : const UserProfile(displayName: null, hasCompletedOnboarding: false);

    final result = await _skipProfileOnboarding(const NoParams());
    result.fold(
      onFailure: (failure) => emit(
        ProfileLoaded(
          profile: currentProfile,
          statusMessage: failure.message,
          isErrorStatus: true,
        ),
      ),
      onSuccess: (_) => emit(
        ProfileLoaded(
          profile: currentProfile.copyWith(hasCompletedOnboarding: true),
          onboardingFinished: true,
        ),
      ),
    );
  }
}
