import 'package:equatable/equatable.dart';

class UserProfile extends Equatable {
  const UserProfile({
    required this.displayName,
    required this.hasCompletedOnboarding,
    this.languageCode = 'en',
  });

  final String? displayName;
  final bool hasCompletedOnboarding;
  final String languageCode;

  bool get hasDisplayName =>
      displayName != null && displayName!.trim().isNotEmpty;

  UserProfile copyWith({
    String? displayName,
    bool clearDisplayName = false,
    bool? hasCompletedOnboarding,
    String? languageCode,
  }) {
    return UserProfile(
      displayName: clearDisplayName ? null : (displayName ?? this.displayName),
      hasCompletedOnboarding:
          hasCompletedOnboarding ?? this.hasCompletedOnboarding,
      languageCode: languageCode ?? this.languageCode,
    );
  }

  @override
  List<Object?> get props => [
    displayName,
    hasCompletedOnboarding,
    languageCode,
  ];
}
