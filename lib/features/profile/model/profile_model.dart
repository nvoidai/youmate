import 'package:equatable/equatable.dart';

class ProfileModel extends Equatable {
  const ProfileModel({
    this.name = 'Your name',
    this.jobTitle = 'Designer',
    this.about = 'Coffee person, open-mic regular, always up for a new café.',
    this.interests = const ['Coffee', 'Live music', 'Books', 'Outdoors'],
  });
  final String name, jobTitle, about;
  final List<String> interests;

  ProfileModel copyWith({String? name, String? jobTitle, String? about, List<String>? interests}) =>
      ProfileModel(
        name: name ?? this.name,
        jobTitle: jobTitle ?? this.jobTitle,
        about: about ?? this.about,
        interests: interests ?? this.interests,
      );

  @override
  List<Object?> get props => [name, jobTitle, about, interests];
}

class ProfilePreferencesModel extends Equatable {
  const ProfilePreferencesModel({
    this.distanceKm = 15,
    this.minimumAge = 24,
    this.maximumAge = 32,
    this.showMe = 'Everyone',
    this.showDistanceAsRange = true,
    this.discoveryPaused = false,
    this.shareLocation = false,
  });
  final double distanceKm, minimumAge, maximumAge;
  final String showMe;
  final bool showDistanceAsRange, discoveryPaused, shareLocation;

  ProfilePreferencesModel copyWith({
    double? distanceKm, double? minimumAge, double? maximumAge, String? showMe,
    bool? showDistanceAsRange, bool? discoveryPaused, bool? shareLocation,
  }) => ProfilePreferencesModel(
    distanceKm: distanceKm ?? this.distanceKm,
    minimumAge: minimumAge ?? this.minimumAge,
    maximumAge: maximumAge ?? this.maximumAge,
    showMe: showMe ?? this.showMe,
    showDistanceAsRange: showDistanceAsRange ?? this.showDistanceAsRange,
    discoveryPaused: discoveryPaused ?? this.discoveryPaused,
    shareLocation: shareLocation ?? this.shareLocation,
  );

  @override
  List<Object?> get props => [
    distanceKm, minimumAge, maximumAge, showMe, showDistanceAsRange,
    discoveryPaused, shareLocation,
  ];
}
