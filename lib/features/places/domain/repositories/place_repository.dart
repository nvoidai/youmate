import '../../../../core/location/location_service.dart';
import '../entities/place.dart';

abstract interface class PlaceRepository {
  Future<List<Place>> nearby({
    required GeoPoint center,
    required PlaceCategory category,
    required double radiusMeters,
  });

  Future<List<Place>> search({
    required String query,
    required GeoPoint center,
    required double radiusMeters,
  });
}
