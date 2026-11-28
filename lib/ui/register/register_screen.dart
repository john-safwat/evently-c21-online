import 'package:evently_c21_online/core/extensions/widget_extension.dart';
import 'package:evently_c21_online/core/provider/app_config_provider.dart';
import 'package:evently_c21_online/core/utils/validators.dart';
import 'package:evently_c21_online/data/firebase/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/extensions/context_extension.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController(
    text: "John",
  );
  final TextEditingController _emailController = TextEditingController(
    text: "john@gmail.com",
  );
  final TextEditingController _passwordController = TextEditingController(
    text: "P@ssw0rd",
  );
  final TextEditingController _confirmPasswordController =
      TextEditingController(text: "P@ssw0rd");

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  bool _isLoading = false;

  void _onSignUpPressed() async {
    if (_isLoading) return;
    if (_formKey.currentState?.validate() ?? false) {
      setState(() {
        _isLoading = true;
      });
      try {
        User? user = await AuthService.registerUserWithEmailAndPassword(
          _emailController.text,
          _passwordController.text,
          _nameController.text,
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("User created successfully"),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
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
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                Center(
                  child: Image.asset(
                    "assets/images/logo_${provider.isDark ? "dark" : "light"}.png",
                    width: context.width * 0.4,
                  ),
                ),
                48.verticalSpacing,
                Text(
                  context.localizations.createYourAccount,
                  style: context.titleLarge!.copyWith(
                    color: context.colors.primary,
                  ),
                ),
                16.verticalSpacing,
                TextFormField(
                  controller: _nameController,
                  keyboardType: TextInputType.name,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  validator: (input) => Validators.validateName(input, context),
                  decoration: InputDecoration(
                    hintText: context.localizations.enterYourName,
                    prefixIcon: const Icon(Icons.person_outline),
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
                16.verticalSpacing,
                TextFormField(
                  controller: _confirmPasswordController,
                  obscureText: _obscureConfirmPassword,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  validator: (input) => Validators.validateConfirmPassword(
                    input,
                    _passwordController.text,
                    context,
                  ),
                  decoration: InputDecoration(
                    hintText: context.localizations.confirmYourPassword,
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          _obscureConfirmPassword = !_obscureConfirmPassword;
                        });
                      },
                      icon: Icon(
                        _obscureConfirmPassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                    ),
                  ),
                ),
                32.verticalSpacing,
                FilledButton(
                  onPressed: _onSignUpPressed,
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(context.localizations.signUp),
                ),
                16.verticalSpacing,
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      context.localizations.alreadyHaveAnAccount,
                      style: context.labelMedium,
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: Text(context.localizations.login),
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
                    // todo sign up with google
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset("assets/images/google.png"),
                      8.horizontalSpacing,
                      Text(context.localizations.signUpWithGoogle),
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
