import 'package:equatable/equatable.dart';

sealed class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object?> get props => [];
}

final class ProfileLoadedEvent extends ProfileEvent {
  const ProfileLoadedEvent();
}

final class ProfileNameSubmitted extends ProfileEvent {
  const ProfileNameSubmitted(this.name);

  final String name;

  @override
  List<Object?> get props => [name];
}

final class ProfileOnboardingSkipped extends ProfileEvent {
  const ProfileOnboardingSkipped();
}
