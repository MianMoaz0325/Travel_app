// File generated normally by the FlutterFire CLI.
//
// IMPORTANT — this file currently contains PLACEHOLDER values. The app
// will not be able to reach Firebase until you replace it with your own
// generated options. To generate the real file:
//
//   1. Install the CLI (one-time):
//        dart pub global activate flutterfire_cli
//   2. From the project root, run:
//        flutterfire configure
//      This logs you into your Firebase account, lets you pick (or create)
//      a Firebase project, registers your Android/iOS/web apps, and
//      OVERWRITES this exact file with real, working values. It also drops
//      `google-services.json` (Android) / `GoogleService-Info.plist` (iOS)
//      into the right native folders automatically.
//
// Until you do that, `Firebase.initializeApp()` in main.dart will throw —
// that is the #1 reason "Firebase auth / Firestore is not working" on a
// freshly generated project.
//
// ignore_for_file: type=lint
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform. '
          'Run `flutterfire configure` to add support for it.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'REPLACE_WITH_flutterfire_configure',
    appId: 'REPLACE_WITH_flutterfire_configure',
    messagingSenderId: 'REPLACE_WITH_flutterfire_configure',
    projectId: 'REPLACE_WITH_flutterfire_configure',
    authDomain: 'REPLACE_WITH_flutterfire_configure',
    storageBucket: 'REPLACE_WITH_flutterfire_configure',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'REPLACE_WITH_flutterfire_configure',
    appId: 'REPLACE_WITH_flutterfire_configure',
    messagingSenderId: 'REPLACE_WITH_flutterfire_configure',
    projectId: 'REPLACE_WITH_flutterfire_configure',
    storageBucket: 'REPLACE_WITH_flutterfire_configure',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'REPLACE_WITH_flutterfire_configure',
    appId: 'REPLACE_WITH_flutterfire_configure',
    messagingSenderId: 'REPLACE_WITH_flutterfire_configure',
    projectId: 'REPLACE_WITH_flutterfire_configure',
    storageBucket: 'REPLACE_WITH_flutterfire_configure',
    iosBundleId: 'com.example.voyagoTravelApp',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'REPLACE_WITH_flutterfire_configure',
    appId: 'REPLACE_WITH_flutterfire_configure',
    messagingSenderId: 'REPLACE_WITH_flutterfire_configure',
    projectId: 'REPLACE_WITH_flutterfire_configure',
    storageBucket: 'REPLACE_WITH_flutterfire_configure',
    iosBundleId: 'com.example.voyagoTravelApp',
  );
}
