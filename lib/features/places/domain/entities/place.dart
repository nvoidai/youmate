import '../../../../core/location/location_service.dart';

enum PlaceCategory {
  all('All', ['cafe', 'restaurant', 'park', 'movie_theater']),
  cafes('Cafés', ['cafe']),
  restaurants('Restaurants', ['restaurant']),
  outdoors('Outdoor', ['park']),
  activities('Activities', ['movie_theater', 'bowling_alley', 'amusement_park']);

  const PlaceCategory(this.label, this.googleTypes);
  final String label;
  final List<String>? googleTypes;
}

class Place {
  const Place({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    this.address = '',
    this.rating,
    this.reviewCount,
    this.openNow,
    this.priceLevel,
    this.primaryType,
    this.websiteUri,
    this.googleMapsUri,
  });

  final String id;
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final double? rating;
  final int? reviewCount;
  final bool? openNow;
  final String? priceLevel;
  final String? primaryType;
  final String? websiteUri;
  final String? googleMapsUri;

  GeoPoint get point => GeoPoint(latitude: latitude, longitude: longitude);

  String get priceLabel => switch (priceLevel) {
        'PRICE_LEVEL_INEXPENSIVE' => '₹',
        'PRICE_LEVEL_MODERATE' => '₹₹',
        'PRICE_LEVEL_EXPENSIVE' => '₹₹₹',
        'PRICE_LEVEL_VERY_EXPENSIVE' => '₹₹₹₹',
        _ => 'Price varies',
      };
}
