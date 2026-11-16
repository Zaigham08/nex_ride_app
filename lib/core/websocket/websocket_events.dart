class WebSocketEvents {
  // Auth
  static const String auth = 'auth';
  static const String authSuccess = 'auth.success';
  static const String authError = 'auth.error';

  // Driver Location
  static const String driverLocationUpdate = 'driver.location_update';
  static const String rideDriverLocation = 'ride.driver_location';

  // Ride Events
  static const String rideNewRequest = 'ride.new_request';
  static const String rideNewOffer = 'ride.new_offer';
  static const String rideOfferAccepted = 'ride.offer_accepted';
  static const String rideOfferRejected = 'ride.offer_rejected';
  static const String rideStatusUpdated = 'ride.status_updated';
}

class WsMessage {
  final String event;
  final dynamic data;
  final String? timestamp;

  const WsMessage({
    required this.event,
    this.data,
    this.timestamp,
  });

  factory WsMessage.fromJson(Map<String, dynamic> json) {
    return WsMessage(
      event: json['event'] as String? ?? '',
      data: json['data'],
      timestamp: json['timestamp'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'event': event,
    };
    if (data != null) map['data'] = data;
    if (timestamp != null) map['timestamp'] = timestamp;
    return map;
  }
}
