import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Stores the YouMate session in platform-backed secure storage.
class SessionStore {
  SessionStore({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const _accessTokenKey = 'youmate.access_token';
  static const _refreshTokenKey = 'youmate.refresh_token';
  static const _userIdKey = 'youmate.user_id';
  static const _userNameKey = 'youmate.user_name';

  final FlutterSecureStorage _storage;

  Future<String?> get accessToken => _storage.read(key: _accessTokenKey);
  Future<String?> get refreshToken => _storage.read(key: _refreshTokenKey);
  Future<String?> get userId => _storage.read(key: _userIdKey);
  Future<bool> get hasSession async => (await accessToken)?.isNotEmpty == true;

  Future<void> saveSession(Map<String, dynamic> auth) async {
    final access = auth['accessToken']?.toString();
    final refresh = auth['refreshToken']?.toString();
    if (access == null || access.isEmpty || refresh == null || refresh.isEmpty) {
      throw const FormatException('The authentication response did not contain both tokens.');
    }
    await _storage.write(key: _accessTokenKey, value: access);
    await _storage.write(key: _refreshTokenKey, value: refresh);
    final userId = auth['id']?.toString();
    final name = auth['name']?.toString();
    if (userId != null) await _storage.write(key: _userIdKey, value: userId);
    if (name != null) await _storage.write(key: _userNameKey, value: name);
  }

  Future<void> clear() async {
    await Future.wait([
      _storage.delete(key: _accessTokenKey),
      _storage.delete(key: _refreshTokenKey),
      _storage.delete(key: _userIdKey),
      _storage.delete(key: _userNameKey),
    ]);
  }
}
