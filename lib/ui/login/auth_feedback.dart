import 'package:evently_c21_online/core/extensions/context_extension.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

String authError(BuildContext context, Object error, {bool google = false}) {
  final strings = context.localizations;
  final code = error is FirebaseAuthException ? error.code : null;
  return switch (code) {
    'invalid-email' => strings.enterValidEmail,
    'user-disabled' => strings.accountDisabled,
    'too-many-requests' => strings.authRateLimit,
    'network-request-failed' => strings.authNetworkError,
    'email-already-in-use' => strings.emailInUse,
    'weak-password' => strings.passwordWeak,
    'popup-blocked' => strings.popupBlocked,
    _ when google => strings.googleUnavailable,
    'user-not-found' ||
    'wrong-password' ||
    'invalid-credential' => strings.invalidCredentials,
    _ => strings.authUnavailable,
  };
}

void notifyAuth(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
