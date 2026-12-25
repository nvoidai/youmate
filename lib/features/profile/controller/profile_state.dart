import 'package:equatable/equatable.dart';
import '../model/profile_model.dart';

class ProfileState extends Equatable {
  const ProfileState({
    this.profile = const ProfileModel(),
    this.preferences = const ProfilePreferencesModel(),
    this.isLoading = false,
    this.isSaving = false,
    this.saveSucceeded = false,
    this.errorMessage,
  });

  final ProfileModel profile;
  final ProfilePreferencesModel preferences;
  final bool isLoading;
  final bool isSaving;
  final bool saveSucceeded;
  final String? errorMessage;

  ProfileState copyWith({
    ProfileModel? profile,
    ProfilePreferencesModel? preferences,
    bool? isLoading,
    bool? isSaving,
    bool? saveSucceeded,
    String? errorMessage,
    bool clearError = false,
    bool clearSaveSucceeded = false,
  }) => ProfileState(
    profile: profile ?? this.profile,
    preferences: preferences ?? this.preferences,
    isLoading: isLoading ?? this.isLoading,
    isSaving: isSaving ?? this.isSaving,
    saveSucceeded: clearSaveSucceeded ? false : saveSucceeded ?? this.saveSucceeded,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );

  @override
  List<Object?> get props => [
    profile, preferences, isLoading, isSaving, saveSucceeded, errorMessage,
  ];
}
