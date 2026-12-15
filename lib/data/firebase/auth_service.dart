import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  static FirebaseAuth get _auth => FirebaseAuth.instance;

  static User _requireUser(UserCredential credential) {
    final user = credential.user;
    if (user == null) throw FirebaseAuthException(code: 'missing-user');
    return user;
  }

  // Firebase signs the new account in before profile updates take place.
  // A failed verification email must not prompt a second account creation.
  static Future<bool> registerUserWithEmailAndPassword(
    String email,
    String password,
    String displayName,
  ) async {
    final user = _requireUser(
      await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      ),
    );
    try {
      await user.updateDisplayName(displayName.trim());
      await user.sendEmailVerification();
      return true;
    } on FirebaseAuthException {
      return false;
    }
  }

  static Future<void> signInWithEmailAndPassword(
    String email,
    String password,
  ) async {
    _requireUser(
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      ),
    );
  }

  static Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (error) {
      // Keep the response the same for registered and unregistered emails.
      if (error.code != 'user-not-found') rethrow;
    }
  }

  static const _serverClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
  );
  static final _googleReady = GoogleSignIn.instance.initialize(
    serverClientId: _serverClientId.isEmpty ? null : _serverClientId,
  );

  static Future<bool> signInWithGoogle() async {
    if (kIsWeb) {
      try {
        _requireUser(await _auth.signInWithPopup(GoogleAuthProvider()));
        return true;
      } on FirebaseAuthException catch (error) {
        if (error.code == 'popup-closed-by-user' ||
            error.code == 'cancelled-popup-request') {
          return false;
        }
        rethrow;
      }
    }

    if (defaultTargetPlatform != TargetPlatform.android) {
      throw FirebaseAuthException(code: 'google-unavailable');
    }
    try {
      await _googleReady;
      final account = await GoogleSignIn.instance.authenticate();
      final token = account.authentication.idToken;
      if (token == null || token.isEmpty) {
        throw FirebaseAuthException(code: 'google-unavailable');
      }
      final credential = GoogleAuthProvider.credential(idToken: token);
      _requireUser(await _auth.signInWithCredential(credential));
      return true;
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) return false;
      throw FirebaseAuthException(code: 'google-unavailable');
    }
  }

  static bool isUserLoggedIn() => _auth.currentUser != null;
  static String get userName => _auth.currentUser?.displayName ?? '';
  static String get email => _auth.currentUser?.email ?? '';
  static Future<void> logout() => _auth.signOut();
}
