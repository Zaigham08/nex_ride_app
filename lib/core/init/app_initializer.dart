import 'package:dio/dio.dart';

import '../../app/config/app_config.dart';

/// Handles warm‑up of the backend on each app launch.
class AppInitializer {
  /// Calls the health endpoint every time the app starts.
  /// Errors are ignored so they do not block the UI.
  static Future<void> warmUpBackend() async {
    try {
      final dio = Dio();
      await dio.get(
        '${AppConfig.apiBaseUrl}/health',
        options: Options(validateStatus: (_) => true),
      );
    } catch (_) {
      // Swallow any exceptions – warm‑up is non‑critical.
    }
  }
}
