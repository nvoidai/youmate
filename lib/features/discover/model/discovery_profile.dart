import 'package:equatable/equatable.dart';

class DiscoveryProfile extends Equatable {
  const DiscoveryProfile({
    required this.id,
    required this.name,
    required this.age,
    required this.initial,
    required this.bio,
    required this.interests,
    required this.distance,
    required this.firstDateIdea,
    this.imageUrl,
    this.occupation,
  });

  final String id;
  final String name;
  final int age;
  final String initial;
  final String bio;
  final List<String> interests;
  final String distance;
  final String firstDateIdea;
  final String? imageUrl;
  final String? occupation;

  factory DiscoveryProfile.fromJson(Map<String, dynamic> json) {
    final name = (json['display_name'] ?? 'YouMate member').toString();
    final rawInterests = json['interests'];
    final interests = rawInterests is List
        ? rawInterests.map((item) {
            if (item is Map) return (item['name'] ?? item['slug'] ?? '').toString();
            return item.toString();
          }).where((value) => value.isNotEmpty).toList()
        : <String>[];
    final distanceKm = json['distance_km'];
    return DiscoveryProfile(
      id: (json['account_id'] ?? json['id'] ?? '').toString(),
      name: name,
      age: (json['age'] as num?)?.toInt() ?? 18,
      initial: name.isEmpty ? 'Y' : name.substring(0, 1).toUpperCase(),
      bio: (json['bio'] ?? '').toString(),
      interests: interests,
      distance: distanceKm == null ? 'Distance hidden' : 'Within $distanceKm km',
      firstDateIdea: 'Explore a date idea together',
      imageUrl: json['image_url']?.toString(),
      occupation: json['occupation']?.toString(),
    );
  }

  @override
  List<Object?> get props => [
        id, name, age, initial, bio, interests, distance,
        firstDateIdea, imageUrl, occupation,
      ];
}
