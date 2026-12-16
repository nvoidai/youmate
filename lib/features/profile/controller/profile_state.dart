import 'package:equatable/equatable.dart';
import '../model/profile_model.dart';

class ProfileState extends Equatable {
  const ProfileState({
    this.profile = const ProfileModel(),
    this.preferences = const ProfilePreferencesModel(),
  });
  final ProfileModel profile;
  final ProfilePreferencesModel preferences;

  ProfileState copyWith({ProfileModel? profile, ProfilePreferencesModel? preferences}) =>
      ProfileState(
        profile: profile ?? this.profile,
        preferences: preferences ?? this.preferences,
      );

  @override
  List<Object?> get props => [profile, preferences];
}
