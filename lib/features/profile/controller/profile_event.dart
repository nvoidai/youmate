import 'package:equatable/equatable.dart';

sealed class ProfileEvent extends Equatable {
  const ProfileEvent();
  @override
  List<Object?> get props => [];
}

class ProfileLoadRequested extends ProfileEvent {
  const ProfileLoadRequested();
}

class ProfileFieldChanged extends ProfileEvent {
  const ProfileFieldChanged({required this.field, required this.value});
  final String field;
  final String value;
  @override
  List<Object?> get props => [field, value];
}

class ProfileInterestToggled extends ProfileEvent {
  const ProfileInterestToggled(this.interest);
  final String interest;
  @override
  List<Object?> get props => [interest];
}

class ProfileProfileSaveRequested extends ProfileEvent {
  const ProfileProfileSaveRequested();
}

class ProfileInterestsSaveRequested extends ProfileEvent {
  const ProfileInterestsSaveRequested();
}

class ProfilePreferencesSaveRequested extends ProfileEvent {
  const ProfilePreferencesSaveRequested();
}

class ProfileDistanceChanged extends ProfileEvent {
  const ProfileDistanceChanged(this.value);
  final double value;
  @override
  List<Object?> get props => [value];
}

class ProfileAgeRangeChanged extends ProfileEvent {
  const ProfileAgeRangeChanged({required this.minimum, required this.maximum});
  final double minimum, maximum;
  @override
  List<Object?> get props => [minimum, maximum];
}

class ProfileShowMeChanged extends ProfileEvent {
  const ProfileShowMeChanged(this.value);
  final String value;
  @override
  List<Object?> get props => [value];
}

class ProfileDistanceRangeToggled extends ProfileEvent {
  const ProfileDistanceRangeToggled(this.value);
  final bool value;
  @override
  List<Object?> get props => [value];
}

class ProfileDiscoveryPausedChanged extends ProfileEvent {
  const ProfileDiscoveryPausedChanged(this.value);
  final bool value;
  @override
  List<Object?> get props => [value];
}

class ProfileLocationSharingChanged extends ProfileEvent {
  const ProfileLocationSharingChanged(this.value);
  final bool value;
  @override
  List<Object?> get props => [value];
}
