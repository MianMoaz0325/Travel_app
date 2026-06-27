/// Single on/off switch for whether the app talks to real Firebase
/// (Auth + Firestore) or runs entirely on in-memory mock repositories.
///
/// - Set to `true` (default) once you've run `flutterfire configure`
///   and replaced `lib/firebase_options.dart` with your real project
///   values — see README → "Connecting Firebase".
/// - `main.dart` automatically flips this to `false` at runtime if
///   `Firebase.initializeApp()` throws (e.g. firebase_options.dart still
///   has placeholder values), so the app degrades gracefully to mock
///   data instead of crashing on launch.
/// - You can also flip it to `false` yourself any time to develop the UI
///   offline without touching your Firebase project.
class AppConfig {
  AppConfig._();

  static bool useFirebase = true;
}
