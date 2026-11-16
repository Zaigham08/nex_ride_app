import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class FirebaseInitializer {
  static Future<void> initialize() async {
    try {
      if (Firebase.apps.isEmpty) {
        // Try platform default (e.g., google-services.json on Android / GoogleService-Info.plist on iOS)
        await Firebase.initializeApp();
      }
    } catch (e) {
      debugPrint('FirebaseInitializer: Note: $e');
    }
  }
}
