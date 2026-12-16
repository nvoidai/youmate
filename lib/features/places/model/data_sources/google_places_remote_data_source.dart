import 'package:dio/dio.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/location/location_service.dart';
import '../place_model.dart';

/// Google Places API (New) REST client.
///
/// Absolute endpoint URLs are used deliberately: this remains valid even when
/// a caller injects a plain Dio() instance without a baseUrl.
class GooglePlacesRemoteDataSource {
  GooglePlacesRemoteDataSource({Dio? dio, String? apiKey})
      : _dio = dio ?? Dio(BaseOptions(
          connectTimeout: const Duration(seconds: 12),
          receiveTimeout: const Duration(seconds: 15),
          headers: const {'Content-Type': 'application/json'},
        )),
        _apiKey = apiKey ?? AppConfig.googlePlacesApiKey;

  static const _nearbyUrl =
      'https://places.googleapis.com/v1/places:searchNearby';
  static const _textSearchUrl =
      'https://places.googleapis.com/v1/places:searchText';

  final Dio _dio;
  final String _apiKey;

  static const _fieldMask = [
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
          'radius': radiusMeters.clamp(100, 50000).toDouble(),
        },
      },
    };

    if (includedTypes != null && includedTypes.isNotEmpty) {
      body['includedTypes'] = includedTypes;
    }

    final data = await _postPlaces(_nearbyUrl, body);
    return _parsePlaces(data);
  }

  Future<List<PlaceModel>> searchText({
    required String query,
    required GeoPoint center,
    required double radiusMeters,
  }) async {
    _requireKey();

    final data = await _postPlaces(_textSearchUrl, {
      'textQuery': query,
      'pageSize': 20,
      'rankPreference': 'DISTANCE',
      'locationBias': {
        'circle': {
          'center': {
            'latitude': center.latitude,
            'longitude': center.longitude,
          },
          'radius': radiusMeters.clamp(100, 50000).toDouble(),
        },
      },
    });

    return _parsePlaces(data);
  }

  Future<Map<String, dynamic>?> _postPlaces(
    String url,
    Map<String, dynamic> body,
  ) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        url,
        data: body,
        options: Options(
          headers: {
            'X-Goog-Api-Key': _apiKey,
            'X-Goog-FieldMask': _fieldMask,
            'Content-Type': 'application/json',
          },
        ),
      );
      return response.data;
    } on DioException catch (error) {
      throw PlacesApiException.fromDio(error);
    }
  }

  List<PlaceModel> _parsePlaces(Map<String, dynamic>? data) {
    final rawPlaces = data?['places'];
    if (rawPlaces is! List) return const [];

    return rawPlaces
        .whereType<Map<String, dynamic>>()
        .map(PlaceModel.fromJson)
        .where(
          (place) =>
              place.id.isNotEmpty &&
              place.latitude != 0 &&
              place.longitude != 0,
        )
        .toList(growable: false);
  }

  void _requireKey() {
    if (_apiKey.trim().isEmpty) {
      throw const PlacesApiException(
        'Places API key is missing. Run with '
        '--dart-define=GOOGLE_PLACES_API_KEY=YOUR_PLACES_KEY.',
      );
    }
  }
}

class PlacesApiException implements Exception {
  const PlacesApiException(this.message);

  final String message;

  factory PlacesApiException.fromDio(DioException error) {
    final response = error.response;
    final statusCode = response?.statusCode;
    final responseMap = _asStringMap(response?.data);
    final googleError = _asStringMap(responseMap?['error']);

    final googleStatus = googleError?['status']?.toString();
    final googleMessage = googleError?['message']?.toString();
    final detail = (googleMessage != null && googleMessage.isNotEmpty)
        ? googleMessage
        : error.message ?? 'Unknown network error';

    if (statusCode == 400) {
      return PlacesApiException(
        'Google rejected the Places request (HTTP 400'
        '${googleStatus == null ? '' : ', $googleStatus'}): $detail',
      );
    }

    if (statusCode == 401 || statusCode == 403) {
      return PlacesApiException(
        'Google denied Places API access (HTTP $statusCode'
        '${googleStatus == null ? '' : ', $googleStatus'}): $detail '
        'Check that Places API (New) is enabled, billing is active, and '
        'the key is allowed to call Places API (New). For this direct REST '
        'request, do not restrict the Places key to Android apps; use an '
        'API restriction for Places API (New).',
      );
    }

    if (statusCode == 429) {
      return PlacesApiException(
        'Google Places quota or rate limit reached (HTTP 429'
        '${googleStatus == null ? '' : ', $googleStatus'}): $detail '
        'Check Places API quotas and billing in Google Cloud Console.',
      );
    }

    if (statusCode != null && statusCode >= 500) {
      return PlacesApiException(
        'Google Places is temporarily unavailable (HTTP $statusCode): $detail',
      );
    }

    if (response == null) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return const PlacesApiException(
            'The request to Google Places timed out. Check your connection '
            'and try again.',
          );
        case DioExceptionType.connectionError:
          return const PlacesApiException(
            'Could not connect to places.googleapis.com. Check internet '
            'access, DNS and any VPN or firewall, then try again.',
          );
        case DioExceptionType.badCertificate:
          return const PlacesApiException(
            'Secure connection to Google Places failed because of a '
            'certificate error.',
          );
        default:
          return PlacesApiException(
            'Could not contact Google Places: '
            '${error.message ?? error.type.name}.',
          );
      }
    }

    return PlacesApiException(
      'Google Places request failed'
      '${statusCode == null ? '' : ' (HTTP $statusCode'}'
      '${statusCode == null ? '' : ')'}: $detail',
    );
  }

  static Map<String, dynamic>? _asStringMap(Object? value) {
    if (value is! Map) return null;
    return value.map(
      (key, value) => MapEntry(key.toString(), value),
    );
  }

  @override
  String toString() => message;
}
