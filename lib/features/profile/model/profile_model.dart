import 'package:equatable/equatable.dart';

class ProfileModel extends Equatable {
  const ProfileModel({
    this.name = '',
    this.jobTitle = '',
    this.about = '',
    this.interests = const [],
  });

  final String name, jobTitle, about;
  final List<String> interests;

  factory ProfileModel.fromJson(Map<String, dynamic> json, List<String> interests) =>
      ProfileModel(
        name: (json['display_name'] ?? '').toString(),
        jobTitle: (json['occupation'] ?? '').toString(),
        about: (json['bio'] ?? '').toString(),
        interests: interests,
      );

  ProfileModel copyWith({
    String? name,
    String? jobTitle,
    String? about,
    List<String>? interests,
  }) => ProfileModel(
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

  factory ProfilePreferencesModel.fromJson(Map<String, dynamic> json) {
    final genders = (json['gender_preferences'] is List)
        ? (json['gender_preferences'] as List).map((value) => value.toString()).toList()
        : <String>[];
    final showMe = genders.isEmpty
        ? 'Everyone'
        : genders.contains('woman')
            ? 'Women'
            : 'Men';
    return ProfilePreferencesModel(
      distanceKm: ((json['max_distance_km'] as num?) ?? 15).toDouble(),
      minimumAge: ((json['min_age'] as num?) ?? 24).toDouble(),
      maximumAge: ((json['max_age'] as num?) ?? 32).toDouble(),
      showMe: showMe,
      showDistanceAsRange: json['show_distance'] as bool? ?? true,
      discoveryPaused: !(json['discovery_enabled'] as bool? ?? true),
      shareLocation: json['share_location_with_matches'] as bool? ?? false,
    );
  }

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

  Map<String, dynamic> toJson() => {
        'min_age': minimumAge.round(),
        'max_age': maximumAge.round(),
        'max_distance_km': distanceKm.round(),
        'gender_preferences': switch (showMe) {
          'Women' => ['woman'],
          'Men' => ['man'],
          _ => <String>[],
        },
        'discovery_enabled': !discoveryPaused,
        'show_distance': showDistanceAsRange,
        'show_online': false,
        'share_location_with_matches': shareLocation,
      };

  @override
  List<Object?> get props => [
        distanceKm, minimumAge, maximumAge, showMe, showDistanceAsRange,
        discoveryPaused, shareLocation,
      ];
}
