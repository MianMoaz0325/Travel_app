import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'app.dart';
import 'firebase_options.dart';
import 'core/config/app_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase is optional at boot: if `flutterfire configure` hasn't been
  // run yet (see firebase_options.dart), initialization will throw. We
  // catch that and fall back to AppConfig.useFirebase = false at runtime
  // so the app still launches with mock data instead of a blank crash
  // screen — flip it back on once your Firebase project is wired up.
  if (AppConfig.useFirebase) {
    try {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    } catch (e) {
      debugPrint('⚠️  Firebase failed to initialize ($e). Falling back to mock data. '
          'Run `flutterfire configure` and see README → "Connecting Firebase".');
      AppConfig.useFirebase = false;
    }
  }

  runApp(const VoyagoApp());
}
