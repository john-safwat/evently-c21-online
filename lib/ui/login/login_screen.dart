import 'package:evently_c21_online/core/extensions/widget_extension.dart';
import 'package:evently_c21_online/core/provider/app_config_provider.dart';
import 'package:evently_c21_online/core/routes/app_routes.dart';
import 'package:evently_c21_online/core/utils/validators.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/extensions/context_extension.dart';
import '../../data/firebase/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;

  GlobalKey<FormState> formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  bool _isLoading = false;

  void _onLoginPressed() async {
    if (formKey.currentState!.validate()) {
      try {
        setState(() {
          _isLoading = true;
        });
        User? user = await AuthService.signInWithEmailAndPassword(
          _emailController.text,
          _passwordController.text,
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("User logged in successfully"),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pushNamed(context, AppRoutes.home);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
        );
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    AppConfigProvider provider = Provider.of<AppConfigProvider>(context);
    return Scaffold(
      body: Form(
        key: formKey,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: ListView(
              children: [
                Center(
                  child: Image.asset(
                    "assets/images/logo_${provider.isDark ? "dark" : "light"}.png",
                    width: context.width * 0.4,
                  ),
                ),
                64.verticalSpacing,
                Text(
                  context.localizations.loginToYourAccount,
                  style: context.titleLarge!.copyWith(
                    color: context.colors.primary,
                  ),
                ),
                16.verticalSpacing,
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  validator: (input) =>
                      Validators.validateEmail(input, context),
                  decoration: InputDecoration(
                    hintText: context.localizations.enterYourEmail,
                    prefixIcon: const Icon(Icons.email_outlined),
                  ),
                ),
                16.verticalSpacing,
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  validator: (input) =>
                      Validators.validatePassword(input, context),
                  decoration: InputDecoration(
                    hintText: context.localizations.enterYourPassword,
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                    ),
                  ),
                ),
                8.verticalSpacing,
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () {
                        Navigator.pushNamed(context, AppRoutes.forgetPassword);
                      },
                      child: Text(context.localizations.forgetPasswordQuestion),
                    ),
                  ],
                ),
                48.verticalSpacing,
                FilledButton(
                  onPressed: _onLoginPressed,
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(context.localizations.login),
                ),
                16.verticalSpacing,
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      context.localizations.dontHaveAnAccount,
                      style: context.labelMedium,
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pushNamed(context, AppRoutes.register);
                      },
                      child: Text(context.localizations.signup),
                    ),
                  ],
                ),
                16.verticalSpacing,
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Divider(
                        color: context.colors.secondary,
                        thickness: 1,
                      ),
                    ),
                    8.horizontalSpacing,
                    Text(context.localizations.or),
                    8.horizontalSpacing,
                    Expanded(
                      child: Divider(
                        color: context.colors.secondary,
                        thickness: 1,
                      ),
                    ),
                  ],
                ),
                16.verticalSpacing,
                OutlinedButton(
                  onPressed: () {
                    // todo login with google
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset("assets/images/google.png"),
                      8.horizontalSpacing,
                      Text(context.localizations.loginWithGoogle),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
