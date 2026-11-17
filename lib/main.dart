import 'package:flutter/material.dart';

import 'app/app.dart';
import 'core/firebase/firebase_initializer.dart';
import 'core/init/app_initializer.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseInitializer.initialize();

  // Warm up backend on first launch
  await AppInitializer.warmUpBackend();
  runApp(const NexRideApp());
}
