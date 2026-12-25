import 'package:dio/dio.dart';
import '../config/app_config.dart';
import 'session_store.dart';

typedef JsonMap = Map<String, dynamic>;

class YouMateApi {
  YouMateApi({required this.sessionStore}) {
    _refreshDio = Dio(BaseOptions(
      baseUrl: _normalizeBaseUrl(AppConfig.authApiBaseUrl),
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 20),
      headers: const {'Accept': 'application/json'},
    ));
    _auth = _createClient(AppConfig.authApiBaseUrl);
    _profile = _createClient(AppConfig.profileApiBaseUrl);
    _communication = _createClient(AppConfig.communicationApiBaseUrl);
    _workspace = _createClient(AppConfig.workspaceApiBaseUrl);
  }

  final SessionStore sessionStore;
  late final Dio _refreshDio;
  late final Dio _auth;
  late final Dio _profile;
  late final Dio _communication;
  late final Dio _workspace;
  Future<bool>? _refreshing;

  Dio _createClient(String baseUrl) {
    final dio = Dio(BaseOptions(
      baseUrl: _normalizeBaseUrl(baseUrl),
      connectTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 25),
      headers: const {'Accept': 'application/json'},
    ));
    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        if (options.extra['public'] != true) {
          final token = await sessionStore.accessToken;
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
        }
        handler.next(options);
      },
      onError: (error, handler) async {
        final request = error.requestOptions;
        if (error.response?.statusCode == 401 &&
            request.extra['retried'] != true &&
            request.extra['skipRefresh'] != true) {
          final refreshed = await _refreshAccessToken();
          if (refreshed) {
            request.extra['retried'] = true;
            try {
              final response = await dio.fetch<dynamic>(request);
              handler.resolve(response);
              return;
            } catch (retryError) {
              handler.reject(retryError is DioException
                  ? retryError
                  : DioException(requestOptions: request, error: retryError));
              return;
            }
          }
        }
        handler.next(error);
      },
    ));
    return dio;
  }

  static String _normalizeBaseUrl(String value) =>
      value.endsWith('/') ? value : '$value/';

  Future<bool> _refreshAccessToken() async {
    final running = _refreshing;
    if (running != null) return running;
    final task = _performRefresh();
    _refreshing = task;
    try {
      return await task;
    } finally {
      _refreshing = null;
    }
  }

  Future<bool> _performRefresh() async {
    final token = await sessionStore.refreshToken;
    if (token == null || token.isEmpty) {
      await sessionStore.clear();
      return false;
    }
    try {
      final response = await _refreshDio.post<dynamic>(
        'youmate/auth/refresh-token',
        data: {'refreshToken': token},
      );
      final body = _asMap(response.data);
      await sessionStore.saveSession(body);
      return true;
    } catch (_) {
      await sessionStore.clear();
      return false;
    }
  }

  Future<JsonMap> sendOtp(String phone) async {
    final normalized = phone.startsWith('+') ? phone : '+91$phone';
    final response = await _auth.post<dynamic>(
      'youmate/auth/otp/send',
      data: {'phone': normalized},
      options: Options(extra: {'public': true, 'skipRefresh': true}),
    );
    return _asMap(response.data);
  }

  Future<JsonMap> verifyOtp({
    required String phone,
    required String otp,
    String? name,
  }) async {
    final normalized = phone.startsWith('+') ? phone : '+91$phone';
    final response = await _auth.post<dynamic>(
      'youmate/auth/otp/verify',
      data: {'phone': normalized, 'otp': otp, if (name?.trim().isNotEmpty == true) 'name': name!.trim()},
      options: Options(extra: {'public': true, 'skipRefresh': true}),
    );
    final body = _asMap(response.data);
    await sessionStore.saveSession(body);
    return body;
  }

  Future<void> signOut() => sessionStore.clear();

  Future<JsonMap> getMyProfile() async =>
      _asMap((await _profile.get<dynamic>('dating/profile/me')).data);

  Future<JsonMap> updateMyProfile(JsonMap data) async =>
      _asMap((await _profile.put<dynamic>('dating/profile/me', data: data)).data);

  Future<JsonMap> getPreferences() async =>
      _asMap((await _profile.get<dynamic>('dating/preferences/me')).data);

  Future<JsonMap> updatePreferences(JsonMap data) async =>
      _asMap((await _profile.put<dynamic>('dating/preferences/me', data: data)).data);

  Future<List<JsonMap>> discover({int page = 0, int size = 20}) async =>
      _asMapList((await _profile.get<dynamic>(
        'dating/discover',
        queryParameters: {'page': page, 'size': size},
      )).data);

  Future<JsonMap> getPublicProfile(int userId) async =>
      _asMap((await _profile.get<dynamic>('dating/profile/$userId')).data);

  Future<JsonMap> addProfilePhoto({required String photoUrl, String? caption}) async =>
      _asMap((await _profile.post<dynamic>(
        'dating/profile/photos',
        data: {'photoUrl': photoUrl, if (caption != null) 'caption': caption},
      )).data);

  Future<void> deleteProfilePhoto(int photoId) async {
    await _profile.delete<dynamic>('dating/profile/photos/$photoId');
  }

  Future<JsonMap> swipe({required int targetUserId, required String action}) async =>
      _asMap((await _communication.post<dynamic>(
        'dating/swipes',
        data: {'targetUserId': targetUserId, 'action': action},
      )).data);

  Future<List<JsonMap>> matches() async =>
      _asMapList((await _communication.get<dynamic>('dating/matches')).data);

  Future<JsonMap> unmatch(int matchId) async =>
      _asMap((await _communication.delete<dynamic>('dating/matches/$matchId')).data);

  Future<JsonMap> block(int targetUserId) async =>
      _asMap((await _communication.post<dynamic>('dating/blocks/$targetUserId')).data);

  Future<List<JsonMap>> blocks() async =>
      _asMapList((await _communication.get<dynamic>('dating/blocks')).data);

  Future<JsonMap> unblock(int targetUserId) async =>
      _asMap((await _communication.delete<dynamic>('dating/blocks/$targetUserId')).data);

  Future<JsonMap> report({
    required int reportedUserId,
    required String category,
    String? details,
  }) async =>
      _asMap((await _communication.post<dynamic>(
        'dating/reports',
        data: {
          'reportedUserId': reportedUserId,
          'category': category,
          if (details?.trim().isNotEmpty == true) 'details': details!.trim(),
        },
      )).data);

  Future<List<JsonMap>> messages({
    required int matchId,
    int beforeId = 0,
    int size = 30,
  }) async =>
      _asMapList((await _communication.get<dynamic>(
        'dating/matches/$matchId/messages',
        queryParameters: {'beforeId': beforeId, 'size': size},
      )).data);

  Future<JsonMap> sendMessage({required int matchId, required String body}) async =>
      _asMap((await _communication.post<dynamic>(
        'dating/matches/$matchId/messages',
        data: {'body': body},
      )).data);

  Future<JsonMap> markMessageRead(int messageId) async =>
      _asMap((await _communication.patch<dynamic>('dating/messages/$messageId/read')).data);

  Future<List<JsonMap>> datePlans() async =>
      _asMapList((await _workspace.get<dynamic>('dating/date-plans')).data);

  Future<JsonMap> createDatePlan({
    required int matchId,
    required String title,
    required DateTime scheduledAt,
    String? googlePlaceId,
    String? placeName,
    String? address,
    String? notes,
  }) async =>
      _asMap((await _workspace.post<dynamic>(
        'dating/date-plans',
        data: {
          'matchId': matchId,
          'title': title,
          'scheduledAt': scheduledAt.toUtc().toIso8601String(),
          if (googlePlaceId != null) 'googlePlaceId': googlePlaceId,
          if (placeName != null) 'placeName': placeName,
          if (address != null) 'address': address,
          if (notes != null) 'notes': notes,
        },
      )).data);

  Future<JsonMap> respondToDatePlan(int datePlanId, String responseValue) async =>
      _asMap((await _workspace.patch<dynamic>(
        'dating/date-plans/$datePlanId/response',
        data: {'response': responseValue},
      )).data);

  Future<JsonMap> cancelDatePlan(int datePlanId) async =>
      _asMap((await _workspace.delete<dynamic>('dating/date-plans/$datePlanId')).data);

  Future<List<JsonMap>> savedPlaces() async =>
      _asMapList((await _workspace.get<dynamic>('dating/places/saved')).data);

  Future<JsonMap> savePlace({
    required String googlePlaceId,
    required String placeName,
    String? address,
    double? latitude,
    double? longitude,
    String? mapsUrl,
  }) async =>
      _asMap((await _workspace.post<dynamic>(
        'dating/places/saved',
        data: {
          'googlePlaceId': googlePlaceId,
          'placeName': placeName,
          if (address != null) 'address': address,
          if (latitude != null) 'latitude': latitude,
          if (longitude != null) 'longitude': longitude,
          if (mapsUrl != null) 'mapsUrl': mapsUrl,
        },
      )).data);

  Future<void> removeSavedPlace(String googlePlaceId) async {
    await _workspace.delete<dynamic>(
      'dating/places/saved/${Uri.encodeComponent(googlePlaceId)}',
    );
  }

  Future<List<JsonMap>> gifts({String? category}) async =>
      _asMapList((await _workspace.get<dynamic>(
        'dating/gifts',
        queryParameters: {
          if (category != null && category != 'All') 'category': category,
        },
      )).data);

  Future<JsonMap> clickGift(int giftId) async =>
      _asMap((await _workspace.post<dynamic>('dating/gifts/$giftId/click')).data);

  Future<List<JsonMap>> offers({String? city}) async =>
      _asMapList((await _workspace.get<dynamic>(
        'dating/offers',
        queryParameters: {if (city?.trim().isNotEmpty == true) 'city': city},
      )).data);

  static JsonMap _asMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return value.map((key, item) => MapEntry(key.toString(), item));
    throw const FormatException('The server returned an unexpected JSON object.');
  }

  static List<JsonMap> _asMapList(dynamic value) {
    if (value is! List) {
      throw const FormatException('The server returned an unexpected JSON list.');
    }
    return value.map((item) => _asMap(item)).toList(growable: false);
  }
}
