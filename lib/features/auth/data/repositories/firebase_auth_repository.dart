import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../models/user_model.dart';
import 'auth_repository.dart';

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({
    fb.FirebaseAuth? firebaseAuth,
    FirebaseFirestore? firestore,
    GoogleSignIn? googleSignIn,
  })  : _auth = firebaseAuth ?? fb.FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance,
        _googleSignIn = googleSignIn ?? GoogleSignIn();

  final fb.FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final GoogleSignIn _googleSignIn;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  // -----------------------------------------------------------------------
  // LOGIN
  // -----------------------------------------------------------------------
  @override
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = await _userFromFirebase(credential.user!);
      return user;
    } on fb.FirebaseAuthException catch (e) {
      throw AuthException(_mapError(e));
    }
  }

  // -----------------------------------------------------------------------
  // SIGN UP
  // -----------------------------------------------------------------------
  @override
  Future<UserModel> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = credential.user!;

      await user.updateDisplayName(fullName);

      await _users.doc(user.uid).set({
        'fullName': fullName,
        'email': email,
        'createdAt': FieldValue.serverTimestamp(),
      });

      final userModel = await _userFromFirebase(user);
      return userModel;
    } on fb.FirebaseAuthException catch (e) {
      throw AuthException(_mapError(e));
    }
  }

  // -----------------------------------------------------------------------
  // GOOGLE SIGN IN
  // -----------------------------------------------------------------------
  @override
  Future<UserModel> signInWithGoogle() async {
    try {
      final googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        throw AuthException('Google sign-in cancelled.');
      }

      final googleAuth = await googleUser.authentication;

      final credential = fb.GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      final user = userCredential.user!;

      await _ensureUser(user.uid,
          email: user.email ?? googleUser.email,
          fullName: user.displayName ?? 'Traveler');

      return await _userFromFirebase(user);
    } on fb.FirebaseAuthException catch (e) {
      throw AuthException(_mapError(e));
    }
  }

  // -----------------------------------------------------------------------
  // APPLE SIGN IN
  // -----------------------------------------------------------------------
  @override
  Future<UserModel> signInWithApple() async {
    try {
      final rawNonce = _generateNonce();
      final nonce = _sha256(rawNonce);

      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: nonce,
      );

      final oauth = fb.OAuthProvider('apple.com').credential(
        idToken: appleCredential.identityToken,
        rawNonce: rawNonce,
      );

      final userCredential = await _auth.signInWithCredential(oauth);
      final user = userCredential.user!;

      final fullName = [
        appleCredential.givenName,
        appleCredential.familyName
      ].where((e) => e != null).join(' ');

      await _ensureUser(
        user.uid,
        email: user.email ?? appleCredential.email ?? '',
        fullName: fullName.isNotEmpty ? fullName : 'Traveler',
      );

      return await _userFromFirebase(user);
    } on fb.FirebaseAuthException catch (e) {
      throw AuthException(_mapError(e));
    }
  }

  // -----------------------------------------------------------------------
  // LOGOUT
  // -----------------------------------------------------------------------
  @override
  Future<void> logout() async {
    await Future.wait([
      _auth.signOut(),
      _googleSignIn.signOut(),
    ]);
  }

  // -----------------------------------------------------------------------
  // SESSION CHECK
  // -----------------------------------------------------------------------
  @override
  Future<UserModel?> getPersistedUser() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    return _userFromFirebase(user);
  }

  // -----------------------------------------------------------------------
  // HELPERS
  // -----------------------------------------------------------------------

  Future<UserModel> _userFromFirebase(fb.User user) async {
    String fullName = user.displayName ?? '';

    if (fullName.isEmpty) {
      final doc = await _users.doc(user.uid).get();
      fullName =
          (doc.data()?['fullName'] as String?) ??
          user.email?.split('@').first ??
          'Traveler';
    }

    return UserModel(
      id: user.uid,
      email: user.email ?? '',
      fullName: fullName,
      token: await user.getIdToken(),
    );
  }

  Future<void> _ensureUser(
    String uid, {
    required String email,
    required String fullName,
  }) async {
    final doc = _users.doc(uid);
    final snapshot = await doc.get();

    if (!snapshot.exists) {
      await doc.set({
        'fullName': fullName,
        'email': email,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }

  String _generateNonce([int length = 32]) {
    const chars =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final rand = Random.secure();
    return List.generate(
      length,
      (_) => chars[rand.nextInt(chars.length)],
    ).join();
  }

  String _sha256(String input) {
    return sha256.convert(utf8.encode(input)).toString();
  }

  String _mapError(fb.FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'email-already-in-use':
        return 'Email already exists.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'invalid-email':
        return 'Invalid email address.';
      case 'network-request-failed':
        return 'Check your internet connection.';
      default:
        return e.message ?? 'Something went wrong.';
    }
  }
}