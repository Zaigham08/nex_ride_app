import 'package:flutter_test/flutter_test.dart';
import 'package:nex_ride_app/core/websocket/websocket_events.dart';

void main() {
  group('WebSocket event parsing tests', () {
    test('parses auth.success event message', () {
      final json = {
        'event': WebSocketEvents.authSuccess,
        'data': {
          'uid': 'user_123',
          'message': 'WebSocket authenticated successfully',
        },
        'timestamp': '2026-11-15T18:00:00Z',
      };

      final msg = WsMessage.fromJson(json);

      expect(msg.event, WebSocketEvents.authSuccess);
      expect(msg.data['uid'], 'user_123');
      expect(msg.timestamp, '2026-11-15T18:00:00Z');
    });

    test('serializes driver.location_update message', () {
      final msg = WsMessage(
        event: WebSocketEvents.driverLocationUpdate,
        data: {
          'latitude': 31.5204,
          'longitude': 74.3587,
          'heading': 120.0,
          'speed': 35.0,
        },
      );

      final json = msg.toJson();

      expect(json['event'], 'driver.location_update');
      expect(json['data']['latitude'], 31.5204);
      expect(json['data']['heading'], 120.0);
    });
  });
}
