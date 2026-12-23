import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../config/app_config.dart';

class YouMateRealtime {
  WebSocket? _socket;
  final StreamController<Map<String, dynamic>> _events =
      StreamController<Map<String, dynamic>>.broadcast();

  Stream<Map<String, dynamic>> get events => _events.stream;

  Future<void> connect(String accessToken) async {
    if (_socket?.readyState == WebSocket.open) return;
    final base = Uri.parse(AppConfig.apiBaseUrl);
    final uri = base.replace(
      scheme: base.scheme == 'https' ? 'wss' : 'ws',
      path: '/youmate/v1/realtime',
      query: null,
      fragment: null,
    );
    final socket = await WebSocket.connect(
      uri.toString(),
      headers: {'Authorization': 'Bearer $accessToken'},
    );
    socket.pingInterval = const Duration(seconds: 25);
    _socket = socket;
    socket.listen(
      (event) {
        try {
          final decoded = jsonDecode(event.toString());
          if (decoded is Map) {
            _events.add(Map<String, dynamic>.from(decoded));
          }
        } catch (_) {
          // Ignore malformed transport events; REST remains the source of truth.
        }
      },
      onError: (Object error, StackTrace stack) {
        _events.add({'type': 'transport.error', 'data': {'message': error.toString()}});
      },
      onDone: () {
        if (identical(_socket, socket)) _socket = null;
      },
      cancelOnError: false,
    );
  }

  void send(Map<String, dynamic> event) {
    final socket = _socket;
    if (socket?.readyState == WebSocket.open) {
      socket!.add(jsonEncode(event));
    }
  }

  Future<void> dispose() async {
    final socket = _socket;
    _socket = null;
    if (socket != null) await socket.close(WebSocketStatus.normalClosure);
    await _events.close();
  }
}
