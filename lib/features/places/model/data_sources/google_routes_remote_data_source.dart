import 'package:dio/dio.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/location/location_service.dart';

class RouteSummary {
  const RouteSummary({required this.distanceMeters, required this.durationSeconds});
  final int distanceMeters;
  final int durationSeconds;

  String get distanceLabel => distanceMeters >= 1000
      ? '${(distanceMeters / 1000).toStringAsFixed(1)} km by road'
      : '$distanceMeters m by road';

  String get durationLabel {
    final minutes = (durationSeconds / 60).round();
    if (minutes < 60) return '$minutes min drive';
    final hours = minutes ~/ 60;
    final remaining = minutes % 60;
    return remaining == 0 ? '$hours hr drive' : '$hours hr $remaining min drive';
  }
}

/// Fetches the selected venue's driving ETA only when its detail page is opened.
/// This avoids a Routes API request for every item in the search list.
class GoogleRoutesRemoteDataSource {
  GoogleRoutesRemoteDataSource({Dio? dio, String? apiKey})
      : _dio = dio ?? Dio(BaseOptions(
          baseUrl: 'https://routes.googleapis.com',
          connectTimeout: const Duration(seconds: 12),
          receiveTimeout: const Duration(seconds: 15),
        )),
        _apiKey = apiKey ?? AppConfig.googleRoutesApiKey;

  final Dio _dio;
  final String _apiKey;

  Future<RouteSummary> computeDrivingRoute({
    required GeoPoint origin,
    required GeoPoint destination,
  }) async {
    if (_apiKey.isEmpty) throw Exception('Add GOOGLE_ROUTES_API_KEY to enable driving time estimates.');
    final response = await _dio.post<Map<String, dynamic>>(
      '/directions/v2:computeRoutes',
      data: {
        'origin': {'location': {'latLng': {'latitude': origin.latitude, 'longitude': origin.longitude}}},
        'destination': {'location': {'latLng': {'latitude': destination.latitude, 'longitude': destination.longitude}}},
        'travelMode': 'DRIVE',
        'routingPreference': 'TRAFFIC_AWARE',
        'computeAlternativeRoutes': false,
        'languageCode': 'en-IN',
        'units': 'METRIC',
      },
      options: Options(headers: {
        'X-Goog-Api-Key': _apiKey,
        'X-Goog-FieldMask': 'routes.duration,routes.distanceMeters',
        'Content-Type': 'application/json',
      }),
    );
    final routes = response.data?['routes'];
    if (routes is! List || routes.isEmpty || routes.first is! Map) {
      throw Exception('No driving route was returned for this venue.');
    }
    final route = routes.first as Map;
    final rawDuration = route['duration']?.toString() ?? '0s';
    final seconds = double.tryParse(rawDuration.replaceAll('s', ''))?.round() ?? 0;
    final rawMeters = route['distanceMeters'];
    if (seconds <= 0 || rawMeters is! num) {
      throw Exception('The route response did not include distance and duration.');
    }
    return RouteSummary(distanceMeters: rawMeters.toInt(), durationSeconds: seconds);
  }
}
