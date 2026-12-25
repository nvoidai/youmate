import 'package:equatable/equatable.dart';

class ProfileModel extends Equatable {
  const ProfileModel({
    this.name = '',
    this.dateOfBirth,
    this.jobTitle = '',
    this.about = '',
    this.interests = const [],
    this.photos = const [],
    this.city = '',
    this.gender = '',
    this.relationshipGoal = '',
    this.isDiscoverable = true,
  });

  final String name, jobTitle, about, city, gender, relationshipGoal;
  final DateTime? dateOfBirth;
  final List<String> interests;
  final List<Map<String, dynamic>> photos;
  final bool isDiscoverable;

  ProfileModel copyWith({
    String? name,
    DateTime? dateOfBirth,
    String? jobTitle,
    String? about,
    List<String>? interests,
    List<Map<String, dynamic>>? photos,
    String? city,
    String? gender,
    String? relationshipGoal,
    bool? isDiscoverable,
  }) => ProfileModel(
    name: name ?? this.name,
    dateOfBirth: dateOfBirth ?? this.dateOfBirth,
    jobTitle: jobTitle ?? this.jobTitle,
    about: about ?? this.about,
    interests: interests ?? this.interests,
    photos: photos ?? this.photos,
    city: city ?? this.city,
    gender: gender ?? this.gender,
    relationshipGoal: relationshipGoal ?? this.relationshipGoal,
    isDiscoverable: isDiscoverable ?? this.isDiscoverable,
  );

  @override
  List<Object?> get props => [
    name, dateOfBirth, jobTitle, about, interests, photos, city, gender, relationshipGoal, isDiscoverable,
  ];
}

class ProfilePreferencesModel extends Equatable {
  const ProfilePreferencesModel({
    this.distanceKm = 50,
    this.minimumAge = 18,
    this.maximumAge = 99,
    this.showMe = 'Everyone',
    this.showDistanceAsRange = true,
    this.discoveryPaused = false,
    this.shareLocation = false,
  });

  final double distanceKm, minimumAge, maximumAge;
  final String showMe;
  final bool showDistanceAsRange, discoveryPaused, shareLocation;

  ProfilePreferencesModel copyWith({
    double? distanceKm,
    double? minimumAge,
    double? maximumAge,
    String? showMe,
    bool? showDistanceAsRange,
    bool? discoveryPaused,
    bool? shareLocation,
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
