import 'package:equatable/equatable.dart';

class DiscoveryProfile extends Equatable {
  const DiscoveryProfile({
    required this.userId,
    required this.name,
    required this.age,
    required this.initial,
    required this.bio,
    required this.interests,
    required this.distance,
    required this.firstDateIdea,
    this.photoUrl,
    this.city,
  });

  final int userId;
  final String name;
  final int age;
  final String initial;
  final String bio;
  final List<String> interests;
  final String distance;
  final String firstDateIdea;
  final String? photoUrl;
  final String? city;

  factory DiscoveryProfile.fromJson(Map<String, dynamic> json) {
    final name = (json['name'] ?? 'YouMate member').toString();
    final dob = DateTime.tryParse((json['dob'] ?? '').toString());
    final age = dob == null
        ? 0
        : DateTime.now().year -
            dob.year -
            ((DateTime.now().month < dob.month ||
                    (DateTime.now().month == dob.month && DateTime.now().day < dob.day))
                ? 1
                : 0);
    final rawInterests = json['interests'];
    final interests = rawInterests is List
        ? rawInterests.map((value) => value.toString()).toList()
        : rawInterests is String && rawInterests.trim().isNotEmpty
            ? rawInterests.split(',').map((value) => value.trim()).where((value) => value.isNotEmpty).toList()
            : <String>[];
    final distanceKm = json['distance_km'];
    final distance = distanceKm is num
        ? 'Within ${distanceKm.toStringAsFixed(1)} km'
        : 'Nearby';
    final headline = (json['headline'] ?? '').toString().trim();
    final about = (json['about_me'] ?? '').toString().trim();
    final occupation = (json['occupation'] ?? '').toString().trim();
    return DiscoveryProfile(
      userId: (json['user_id'] as num).toInt(),
      name: name,
      age: age,
      initial: name.isEmpty ? 'Y' : name.substring(0, 1).toUpperCase(),
      bio: about.isNotEmpty ? about : headline.isNotEmpty ? headline : occupation,
      interests: interests,
      distance: distance,
      firstDateIdea: 'Choose a place together',
      photoUrl: json['primary_photo']?.toString(),
      city: json['city']?.toString(),
    );
  }

  @override
  List<Object?> get props => [
    userId, name, age, initial, bio, interests, distance, firstDateIdea, photoUrl, city,
  ];
}
