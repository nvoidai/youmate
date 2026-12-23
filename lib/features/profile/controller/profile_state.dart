import 'package:equatable/equatable.dart';
import '../model/profile_model.dart';

enum ProfileStatus { initial, loading, saving, loaded, failure }

class ProfileState extends Equatable {
  const ProfileState({
    this.profile = const ProfileModel(),
    this.preferences = const ProfilePreferencesModel(),
    this.status = ProfileStatus.initial,
    this.errorMessage,
    this.successMessage,
  });

  final ProfileModel profile;
  final ProfilePreferencesModel preferences;
  final ProfileStatus status;
  final String? errorMessage;
  final String? successMessage;

  ProfileState copyWith({
    ProfileModel? profile,
    ProfilePreferencesModel? preferences,
    ProfileStatus? status,
    String? errorMessage,
    String? successMessage,
    bool clearError = false,
    bool clearSuccess = false,
  }) => ProfileState(
        profile: profile ?? this.profile,
        preferences: preferences ?? this.preferences,
        status: status ?? this.status,
        errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
        successMessage: clearSuccess ? null : successMessage ?? this.successMessage,
      );

  @override
  List<Object?> get props => [profile, preferences, status, errorMessage, successMessage];
}
