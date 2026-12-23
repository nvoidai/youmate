import '../../../../core/network/youmate_api.dart';
import '../../../../core/location/location_service.dart';
import '../place_model.dart';

class GooglePlacesRemoteDataSource {
  GooglePlacesRemoteDataSource({YouMateApi? api}) : _api = api ?? YouMateApi();

  final YouMateApi _api;

  Future<List<PlaceModel>> searchNearby({
    required GeoPoint center,
    required double radiusMeters,
    List<String>? includedTypes,
  }) async {
    final data = await _api.post('/youmate/v1/places/nearby', data: {
      'latitude': center.latitude,
      'longitude': center.longitude,
      'radius_meters': radiusMeters.round().clamp(100, 50000),
      'included_types': includedTypes,
      'max_result_count': 20,
    });
    return _parsePlaces(data);
  }

  Future<List<PlaceModel>> searchText({
    required String query,
    required GeoPoint center,
    required double radiusMeters,
  }) async {
    final data = await _api.post('/youmate/v1/places/search', data: {
      'text_query': query,
      'latitude': center.latitude,
      'longitude': center.longitude,
      'radius_meters': radiusMeters.round().clamp(100, 50000),
    });
    return _parsePlaces(data);
  }

  List<PlaceModel> _parsePlaces(dynamic data) {
    final rawPlaces = data is Map ? data['places'] : null;
    if (rawPlaces is! List) return const [];
    return rawPlaces
        .whereType<Map>()
        .map((place) => PlaceModel.fromJson(Map<String, dynamic>.from(place)))
        .where((place) => place.id.isNotEmpty)
        .toList(growable: false);
  }
}
