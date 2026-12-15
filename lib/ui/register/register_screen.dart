import 'package:evently_c21_online/ui/login/account_form.dart';
import 'package:flutter/material.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) => const AccountForm(createAccount: true);
}
