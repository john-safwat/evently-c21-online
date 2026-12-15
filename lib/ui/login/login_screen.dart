import 'package:evently_c21_online/data/firebase/auth_service.dart';
import 'package:flutter/material.dart';

import 'account_form.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({
    super.key,
    this.signIn = AuthService.signInWithEmailAndPassword,
    this.googleSignIn = AuthService.signInWithGoogle,
  });

  final Future<void> Function(String, String) signIn;
  final Future<bool> Function() googleSignIn;

  @override
  Widget build(BuildContext context) {
    return AccountForm(signIn: signIn, googleSignIn: googleSignIn);
  }
}
