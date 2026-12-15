import 'package:evently_c21_online/core/extensions/context_extension.dart';
import 'package:evently_c21_online/core/extensions/widget_extension.dart';
import 'package:evently_c21_online/core/provider/app_config_provider.dart';
import 'package:evently_c21_online/core/utils/validators.dart';
import 'package:evently_c21_online/data/firebase/auth_service.dart';
import 'package:evently_c21_online/ui/login/auth_feedback.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ForgetPasswordScreen extends StatefulWidget {
  const ForgetPasswordScreen({
    super.key,
    this.resetPassword = AuthService.resetPassword,
  });

  final Future<void> Function(String) resetPassword;

  @override
  State<ForgetPasswordScreen> createState() => _ForgetPasswordScreenState();
}

class _ForgetPasswordScreenState extends State<ForgetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _prefilled = false;
  bool _busy = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_prefilled) {
      final value = ModalRoute.of(context)?.settings.arguments;
      if (value is String) _email.text = value;
      _prefilled = true;
    }
  }

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    try {
      await widget.resetPassword(_email.text.trim());
      if (!mounted) return;
      notifyAuth(context, context.localizations.resetEmailSent);
      Navigator.maybePop(context);
    } catch (error) {
      if (mounted) notifyAuth(context, authError(context, error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = context.watch<AppConfigProvider>().isDark;
    final strings = context.localizations;
    return Scaffold(
      appBar: AppBar(title: Text(strings.forgetPassword)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 24,
                ),
                children: [
                  Image.asset(
                    'assets/images/forget_password_${dark ? 'dark' : 'light'}.png',
                    height: context.height * 0.34,
                    fit: BoxFit.contain,
                  ),
                  32.verticalSpacing,
                  TextFormField(
                    key: const Key('resetEmail'),
                    controller: _email,
                    enabled: !_busy,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _submit(),
                    autocorrect: false,
                    autofillHints: const [AutofillHints.email],
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    validator: (input) =>
                        Validators.validateEmail(input, context),
                    decoration: InputDecoration(
                      hintText: strings.enterYourEmail,
                      prefixIcon: const Icon(Icons.email_outlined),
                      errorMaxLines: 3,
                    ),
                  ),
                  24.verticalSpacing,
                  FilledButton(
                    onPressed: _busy ? null : _submit,
                    child: _busy
                        ? const SizedBox.square(
                            dimension: 23,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(strings.resetPassword),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
