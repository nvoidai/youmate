import '../../../core/location/location_service.dart';
import 'place.dart';
import 'place_repository.dart';
import 'data_sources/google_places_remote_data_source.dart';

class PlaceRepositoryImpl implements PlaceRepository {
  PlaceRepositoryImpl(this._remote);
  final GooglePlacesRemoteDataSource _remote;

  @override
  Future<List<Place>> nearby({
    required GeoPoint center,
    required PlaceCategory category,
    required double radiusMeters,
  }) {
    return _remote.searchNearby(
      center: center,
      radiusMeters: radiusMeters,
      includedTypes: category.googleTypes,
    );
  }

  @override
  Future<List<Place>> search({
    required String query,
    required GeoPoint center,
    required double radiusMeters,
  }) {
    return _remote.searchText(query: query, center: center, radiusMeters: radiusMeters);
  }
}
