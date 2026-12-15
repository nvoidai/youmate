import 'package:dio/dio.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/location/location_service.dart';
import '../models/place_model.dart';

/// Google Places API (New) REST client.
/// Uses explicit field masks to avoid retrieving unnecessary place fields.
class GooglePlacesRemoteDataSource {
  GooglePlacesRemoteDataSource({Dio? dio, String? apiKey})
      : _dio = dio ?? Dio(BaseOptions(
          baseUrl: 'https://places.googleapis.com',
          connectTimeout: const Duration(seconds: 12),
          receiveTimeout: const Duration(seconds: 15),
          headers: const {'Content-Type': 'application/json'},
        )),
        _apiKey = apiKey ?? AppConfig.googlePlacesApiKey;

  final Dio _dio;
  final String _apiKey;

  static final _fieldMask = const [
    'places.id',
    'places.displayName',
    'places.formattedAddress',
    'places.location',
    'places.rating',
    'places.userRatingCount',
    'places.regularOpeningHours',
    'places.priceLevel',
    'places.primaryType',
    'places.websiteUri',
    'places.googleMapsUri',
  ].join(',');

  Future<List<PlaceModel>> searchNearby({
    required GeoPoint center,
    required double radiusMeters,
    List<String>? includedTypes,
  }) async {
    _requireKey();
    final body = <String, dynamic>{
      'maxResultCount': 20,
      'rankPreference': 'DISTANCE',
      'locationRestriction': {
        'circle': {
          'center': {
            'latitude': center.latitude,
            'longitude': center.longitude,
          },
          'radius': radiusMeters.clamp(100, 50000),
        },
      },
    };
    if (includedTypes != null && includedTypes.isNotEmpty) {
      body['includedTypes'] = includedTypes;
    }
    final response = await _dio.post<Map<String, dynamic>>(
      '/v1/places:searchNearby',
      data: body,
      options: Options(headers: {
        'X-Goog-Api-Key': _apiKey,
        'X-Goog-FieldMask': _fieldMask,
      }),
    );
    return _parsePlaces(response.data);
  }

  Future<List<PlaceModel>> searchText({
    required String query,
    required GeoPoint center,
    required double radiusMeters,
  }) async {
    _requireKey();
    final response = await _dio.post<Map<String, dynamic>>(
      '/v1/places:searchText',
      data: {
        'textQuery': query,
        'pageSize': 20,
        'rankPreference': 'DISTANCE',
        'locationBias': {
          'circle': {
            'center': {
              'latitude': center.latitude,
              'longitude': center.longitude,
            },
            'radius': radiusMeters.clamp(100, 50000),
          },
        },
      },
      options: Options(headers: {
        'X-Goog-Api-Key': _apiKey,
        'X-Goog-FieldMask': _fieldMask,
      }),
    );
    return _parsePlaces(response.data);
  }

  List<PlaceModel> _parsePlaces(Map<String, dynamic>? data) {
    final rawPlaces = data?['places'];
    if (rawPlaces is! List) return const [];
    return rawPlaces
        .whereType<Map<String, dynamic>>()
        .map(PlaceModel.fromJson)
        .where((place) => place.id.isNotEmpty && place.latitude != 0 && place.longitude != 0)
        .toList(growable: false);
  }

  void _requireKey() {
    if (_apiKey.isEmpty) {
      throw const PlacesApiException(
        'Google Places is not configured. Add GOOGLE_PLACES_API_KEY with --dart-define.',
      );
    }
  }
}

class PlacesApiException implements Exception {
  const PlacesApiException(this.message);
  final String message;
  @override
  String toString() => message;
}
