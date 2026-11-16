import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../../app/config/app_config.dart';
import '../firebase/firebase_auth_service.dart';
import 'websocket_events.dart';

enum WsConnectionState {
  disconnected,
  connecting,
  authenticating,
  connected,
  reconnecting,
  error,
}

abstract class WebSocketManager {
  WsConnectionState get state;
  Stream<WsConnectionState> get stateStream;
  Stream<WsMessage> get messageStream;

  Future<void> connect();
  void disconnect();
  void send(String event, dynamic data);
  void sendDriverLocation({
    required double latitude,
    required double longitude,
    double? heading,
    double? speed,
  });
}

class WebSocketManagerImpl implements WebSocketManager {
  final FirebaseAuthService _authService;
  final String _wsUrl;

  WebSocketChannel? _channel;
  StreamSubscription? _channelSubscription;
  Timer? _reconnectTimer;
  int _reconnectAttempts = 0;
  bool _isDisposed = false;

  final _stateController = StreamController<WsConnectionState>.broadcast();
  final _messageController = StreamController<WsMessage>.broadcast();

  WsConnectionState _state = WsConnectionState.disconnected;

  WebSocketManagerImpl({required this._authService, String? wsUrl})
    : _wsUrl = wsUrl ?? AppConfig.websocketUrl;

  @override
  WsConnectionState get state => _state;

  @override
  Stream<WsConnectionState> get stateStream => _stateController.stream;

  @override
  Stream<WsMessage> get messageStream => _messageController.stream;

  void _updateState(WsConnectionState newState) {
    if (_state != newState && !_isDisposed) {
      _state = newState;
      _stateController.add(newState);
      debugPrint('WebSocketManager: State changed to $newState');
    }
  }

  @override
  Future<void> connect() async {
    if (_state == WsConnectionState.connected ||
        _state == WsConnectionState.connecting ||
        _state == WsConnectionState.authenticating) {
      return;
    }

    _updateState(WsConnectionState.connecting);

    try {
      final token = await _authService.getIdToken();
      if (token == null || token.isEmpty) {
        debugPrint(
          'WebSocketManager: Cannot connect, user is not authenticated',
        );
        _updateState(WsConnectionState.disconnected);
        return;
      }

      final uri = Uri.parse(_wsUrl);
      _channel = WebSocketChannel.connect(uri);

      _updateState(WsConnectionState.authenticating);

      // Perform auth handshake immediately
      final authPayload = jsonEncode({
        'event': WebSocketEvents.auth,
        'token': token,
      });
      _channel!.sink.add(authPayload);

      _channelSubscription = _channel!.stream.listen(
        _onMessageReceived,
        onError: _onError,
        onDone: _onDone,
        cancelOnError: true,
      );
    } catch (e) {
      debugPrint('WebSocketManager: Connection exception: $e');
      _onError(e);
    }
  }

  void _onMessageReceived(dynamic rawData) {
    try {
      final decoded = jsonDecode(rawData as String) as Map<String, dynamic>;
      final msg = WsMessage.fromJson(decoded);

      debugPrint('WebSocketManager: Received event: ${msg.event}');

      if (msg.event == WebSocketEvents.authSuccess) {
        _reconnectAttempts = 0;
        _updateState(WsConnectionState.connected);
      } else if (msg.event == WebSocketEvents.authError) {
        debugPrint('WebSocketManager: Auth failed on WebSocket');
        _updateState(WsConnectionState.error);
        disconnect();
        return;
      }

      if (!_isDisposed) {
        _messageController.add(msg);
      }
    } catch (e) {
      debugPrint('WebSocketManager: Error decoding message: $e');
    }
  }

  void _onError(dynamic error) {
    debugPrint('WebSocketManager: Socket error: $error');
    _updateState(WsConnectionState.error);
    _scheduleReconnect();
  }

  void _onDone() {
    debugPrint('WebSocketManager: Connection closed by remote/local');
    if (_state != WsConnectionState.disconnected) {
      _scheduleReconnect();
    }
  }

  void _scheduleReconnect() {
    _cleanupChannel();

    if (_isDisposed || !_authService.isAuthenticated) {
      _updateState(WsConnectionState.disconnected);
      return;
    }

    _updateState(WsConnectionState.reconnecting);
    _reconnectTimer?.cancel();

    // Exponential backoff with jitter: min 2s, max 30s
    _reconnectAttempts++;
    final backoffSeconds = min(pow(2, _reconnectAttempts).toInt(), 30);
    final jitter = Random().nextInt(1000);
    final delay = Duration(seconds: backoffSeconds, milliseconds: jitter);

    debugPrint(
      'WebSocketManager: Reconnecting in ${delay.inSeconds}s (attempt $_reconnectAttempts)...',
    );

    _reconnectTimer = Timer(delay, () {
      if (!_isDisposed && _authService.isAuthenticated) {
        connect();
      }
    });
  }

  @override
  void disconnect() {
    _reconnectTimer?.cancel();
    _reconnectAttempts = 0;
    _cleanupChannel();
    _updateState(WsConnectionState.disconnected);
  }

  void _cleanupChannel() {
    _channelSubscription?.cancel();
    _channelSubscription = null;
    try {
      _channel?.sink.close();
    } catch (_) {}
    _channel = null;
  }

  @override
  void send(String event, dynamic data) {
    if (_state != WsConnectionState.connected || _channel == null) {
      debugPrint('WebSocketManager: Cannot send $event, socket not connected');
      return;
    }

    try {
      final payload = jsonEncode({'event': event, 'data': data});
      _channel!.sink.add(payload);
    } catch (e) {
      debugPrint('WebSocketManager: Send error: $e');
    }
  }

  @override
  void sendDriverLocation({
    required double latitude,
    required double longitude,
    double? heading,
    double? speed,
  }) {
    send(WebSocketEvents.driverLocationUpdate, {
      'latitude': latitude,
      'longitude': longitude,
      'heading': ?heading,
      'speed': ?speed,
    });
  }

  void dispose() {
    _isDisposed = true;
    disconnect();
    _stateController.close();
    _messageController.close();
  }
}
