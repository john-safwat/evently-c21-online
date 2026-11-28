import 'package:evently_c21_online/core/extensions/widget_extension.dart';
import 'package:evently_c21_online/core/provider/app_config_provider.dart';
import 'package:evently_c21_online/core/utils/validators.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/extensions/context_extension.dart';

class ForgetPasswordScreen extends StatefulWidget {
  const ForgetPasswordScreen({super.key});

  @override
  State<ForgetPasswordScreen> createState() => _ForgetPasswordScreenState();
}

class _ForgetPasswordScreenState extends State<ForgetPasswordScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _onResetPasswordPressed() {
    if (_formKey.currentState?.validate() ?? false) {
      // todo reset password
    }
  }

  @override
  Widget build(BuildContext context) {
    AppConfigProvider provider = Provider.of<AppConfigProvider>(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(context.localizations.forgetPassword),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                24.verticalSpacing,
                // Replace with Image.asset("assets/images/forget_password.png") once the asset is added
                Center(
                  child: Image.asset("assets/images/forget_password_${provider.isDark?"dark":"light"}.png"),
                ),
                32.verticalSpacing,
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  validator: (input) => Validators.validateEmail(input, context),
                  decoration: InputDecoration(
                    hintText: context.localizations.enterYourEmail,
                    prefixIcon: const Icon(Icons.email_outlined),
                  ),
                ),
                24.verticalSpacing,
                FilledButton(
                  onPressed: _onResetPasswordPressed,
                  child: Text(context.localizations.resetPassword),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
