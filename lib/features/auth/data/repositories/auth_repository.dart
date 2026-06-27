import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

/// Thrown by [AuthRepository] on any failed auth operation. The BLoC
/// catches this and maps [message] straight into AuthError state —
/// keeps error text in one place (here) instead of scattered through UI.
class AuthException implements Exception {
  AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Contract the BLoC depends on. Swap [MockAuthRepository] for a real
/// `ApiAuthRepository` (Dio/http + your backend) without touching any
/// BLoC or UI code — that's the whole point of the repository layer.
abstract class AuthRepository {
  Future<UserModel> login({required String email, required String password});

  Future<UserModel> signUp({
    required String fullName,
    required String email,
    required String password,
  });

  Future<UserModel> signInWithGoogle();

  Future<UserModel> signInWithApple();

  Future<void> logout();

  /// Returns the persisted user if a session was previously saved
  /// (used on app start by AuthBloc to decide Splash -> Home vs Splash -> Login).
  Future<UserModel?> getPersistedUser();
}

/// In-memory / local mock implementation so the app is fully runnable and
/// demo-able without a backend. Replace the body of each method with real
/// HTTP calls when your API is ready — the method signatures stay the same.
class FirebaseAuthRepository implements AuthRepository {
  static const _prefsUserKey = 'voyago_session_user';

  @override
  Future<UserModel> login({required String email, required String password}) async {
    await Future.delayed(const Duration(milliseconds: 1100));

    if (password.length < 6) {
      throw AuthException('Incorrect email or password.');
    }

    final user = UserModel(
      id: 'user_${email.hashCode}',
      email: email,
      fullName: email.split('@').first,
      token: 'mock_token_${DateTime.now().millisecondsSinceEpoch}',
    );

    await _persistUser(user);
    return user;
  }

  @override
  Future<UserModel> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 1200));

    final user = UserModel(
      id: 'user_${email.hashCode}',
      email: email,
      fullName: fullName,
      token: 'mock_token_${DateTime.now().millisecondsSinceEpoch}',
    );

    await _persistUser(user);
    return user;
  }

  @override
  Future<UserModel> signInWithGoogle() async {
    await Future.delayed(const Duration(milliseconds: 900));
    final user = UserModel(
      id: 'google_user',
      email: 'traveler@gmail.com',
      fullName: 'Google Traveler',
      token: 'mock_google_token',
    );
    await _persistUser(user);
    return user;
  }

  @override
  Future<UserModel> signInWithApple() async {
    await Future.delayed(const Duration(milliseconds: 900));
    final user = UserModel(
      id: 'apple_user',
      email: 'traveler@icloud.com',
      fullName: 'Apple Traveler',
      token: 'mock_apple_token',
    );
    await _persistUser(user);
    return user;
  }

  @override
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefsUserKey);
  }

  @override
  Future<UserModel?> getPersistedUser() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsUserKey);
    if (raw == null) return null;

    // Lightweight manual decode to avoid pulling in dart:convert ceremony
    // for such a small payload; swap for jsonDecode if the model grows.
    final parts = raw.split('|');
    if (parts.length < 3) return null;
    return UserModel(id: parts[0], email: parts[1], fullName: parts[2]);
  }

  Future<void> _persistUser(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsUserKey, '${user.id}|${user.email}|${user.fullName}');
  }
}
