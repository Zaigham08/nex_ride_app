class AppConfig {
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://nex-ride.onrender.com/api/v1',
  );

  static const String websocketUrl = String.fromEnvironment(
    'WEBSOCKET_URL',
    defaultValue: 'wss://nex-ride.onrender.com/ws',
  );

  static const String geoapifyTileUrl = String.fromEnvironment(
    'GEOAPIFY_TILE_URL',
    defaultValue:
        'https://maps.geoapify.com/v1/tile/osm-bright/{z}/{x}/{y}.png',
  );

  static const String geoapifyTileApiKey = String.fromEnvironment(
    'GEOAPIFY_TILE_API_KEY',
    defaultValue: '4c43097483804a18952bf5dbc5fdd5f2',
  );

  /// OpenStreetMap standard fallback if no Geoapify key is provided
  static const String osmFallbackTileUrl =
      'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

  static String get effectiveTileUrl {
    if (geoapifyTileApiKey.isNotEmpty) {
      return '$geoapifyTileUrl?apiKey=$geoapifyTileApiKey';
    }
    return osmFallbackTileUrl;
  }

  static const String appName = 'NexRide';
  static const String currency = 'PKR';
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);
}
