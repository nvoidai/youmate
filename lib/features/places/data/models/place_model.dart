import '../../domain/entities/place.dart';

class PlaceModel extends Place {
  const PlaceModel({
    required super.id,
    required super.name,
    required super.latitude,
    required super.longitude,
    super.address,
    super.rating,
    super.reviewCount,
    super.openNow,
    super.priceLevel,
    super.primaryType,
    super.websiteUri,
    super.googleMapsUri,
  });

  factory PlaceModel.fromJson(Map<String, dynamic> json) {
    final displayName = json['displayName'];
    final location = json['location'];
    final hours = json['regularOpeningHours'];
    return PlaceModel(
      id: (json['id'] ?? '').toString(),
      name: (displayName is Map ? displayName['text'] : null)?.toString() ?? 'Place',
      address: (json['formattedAddress'] ?? '').toString(),
      latitude: _asDouble(location is Map ? location['latitude'] : null),
      longitude: _asDouble(location is Map ? location['longitude'] : null),
      rating: json['rating'] == null ? null : _asDouble(json['rating']),
      reviewCount: json['userRatingCount'] is num ? (json['userRatingCount'] as num).toInt() : null,
      openNow: hours is Map && hours['openNow'] is bool ? hours['openNow'] as bool : null,
      priceLevel: json['priceLevel']?.toString(),
      primaryType: json['primaryType']?.toString(),
      websiteUri: json['websiteUri']?.toString(),
      googleMapsUri: json['googleMapsUri']?.toString(),
    );
  }

  static double _asDouble(dynamic value) => value is num ? value.toDouble() : 0;
}
