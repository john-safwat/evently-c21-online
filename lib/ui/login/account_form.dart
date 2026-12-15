import 'package:evently_c21_online/core/extensions/context_extension.dart';
import 'package:evently_c21_online/core/extensions/widget_extension.dart';
import 'package:evently_c21_online/core/provider/app_config_provider.dart';
import 'package:evently_c21_online/core/routes/app_routes.dart';
import 'package:evently_c21_online/core/utils/validators.dart';
import 'package:evently_c21_online/data/firebase/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'auth_feedback.dart';

class AccountForm extends StatefulWidget {
  const AccountForm({
    super.key,
    this.createAccount = false,
    this.signIn = AuthService.signInWithEmailAndPassword,
    this.googleSignIn = AuthService.signInWithGoogle,
  });

  final bool createAccount;
  final Future<void> Function(String, String) signIn;
  final Future<bool> Function() googleSignIn;

  @override
  State<AccountForm> createState() => _AccountFormState();
}

class _AccountFormState extends State<AccountForm> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  bool _usingGoogle = false;
  bool _hidePassword = true;
  bool _hideConfirm = true;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit({bool google = false}) async {
    if (_busy || (!google && !_formKey.currentState!.validate())) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _usingGoogle = google;
    });
    try {
      bool? profileComplete;
      if (google) {
        if (!await widget.googleSignIn()) return;
      } else if (widget.createAccount) {
        profileComplete = await AuthService.registerUserWithEmailAndPassword(
          _email.text.trim(),
          _password.text,
          _name.text.trim(),
        );
      } else {
        await widget.signIn(_email.text.trim(), _password.text);
      }
      if (!mounted) return;
      if (!google) TextInput.finishAutofillContext();
      if (profileComplete != null) {
        notifyAuth(
          context,
          profileComplete
              ? context.localizations.checkVerificationEmail
              : context.localizations.profileIncomplete,
        );
      }
      Navigator.of(context)
          .pushNamedAndRemoveUntil(AppRoutes.home, (_) => false);
    } catch (error) {
      if (mounted) {
        notifyAuth(context, authError(context, error, google: google));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _passwordField({bool confirm = false}) {
    final strings = context.localizations;
    final hidden = confirm ? _hideConfirm : _hidePassword;
    return TextFormField(
      key: Key(confirm ? 'confirmPassword' : 'accountPassword'),
      controller: confirm ? _confirm : _password,
      enabled: !_busy,
      obscureText: hidden,
      keyboardType: TextInputType.visiblePassword,
      autofillHints: [
        widget.createAccount
            ? AutofillHints.newPassword
            : AutofillHints.password,
      ],
      enableSuggestions: false,
      autocorrect: false,
      textInputAction: widget.createAccount && !confirm
          ? TextInputAction.next
          : TextInputAction.done,
      onFieldSubmitted: widget.createAccount && !confirm
          ? null
          : (_) => _submit(),
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: (input) {
        if (confirm) {
          return Validators.validateConfirmPassword(
            input,
            _password.text,
            context,
          );
        }
        if (widget.createAccount) {
          return Validators.validatePassword(input, context);
        }
        // Existing accounts may predate the current password strength policy.
        return input == null || input.isEmpty
            ? strings.enterYourPassword
            : null;
      },
      decoration: InputDecoration(
        hintText: confirm
            ? strings.confirmYourPassword
            : strings.enterYourPassword,
        errorMaxLines: 4,
        prefixIcon: const Icon(Icons.lock_outline),
        suffixIcon: IconButton(
          tooltip: hidden ? strings.showPassword : strings.hidePassword,
          onPressed: _busy
              ? null
              : () {
                  setState(() {
                    if (confirm) {
                      _hideConfirm = !_hideConfirm;
                    } else {
                      _hidePassword = !_hidePassword;
                    }
                  });
                },
          icon: Icon(
            hidden ? Icons.visibility_off_outlined : Icons.visibility_outlined,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.localizations;
    final dark = context.watch<AppConfigProvider>().isDark;
    final create = widget.createAccount;
    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: AutofillGroup(
              onDisposeAction: AutofillContextAction.cancel,
              child: Form(
                key: _formKey,
                child: ListView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.symmetric(
                    vertical: 24,
                    horizontal: 16,
                  ),
                  children: [
                    Center(
                      child: Image.asset(
                        'assets/images/logo_${dark ? 'dark' : 'light'}.png',
                        width: 164,
                        semanticLabel: strings.appName,
                      ),
                    ),
                    (context.height < 650 ? 32 : 56).verticalSpacing,
                    Text(
                      create
                          ? strings.createYourAccount
                          : strings.loginToYourAccount,
                      style: context.titleLarge?.copyWith(
                        color: context.colors.primary,
                      ),
                    ),
                    20.verticalSpacing,
                    if (create) ...[
                      TextFormField(
                        controller: _name,
                        enabled: !_busy,
                        keyboardType: TextInputType.name,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.name],
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        validator: (input) =>
                            Validators.validateName(input, context),
                        decoration: InputDecoration(
                          hintText: strings.enterYourName,
                          prefixIcon: const Icon(Icons.person_outline),
                          errorMaxLines: 3,
                        ),
                      ),
                      16.verticalSpacing,
                    ],
                    TextFormField(
                      key: const Key('accountEmail'),
                      controller: _email,
                      enabled: !_busy,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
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
                    16.verticalSpacing,
                    _passwordField(),
                    if (create) ...[
                      16.verticalSpacing,
                      _passwordField(confirm: true),
                      24.verticalSpacing,
                    ] else ...[
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: TextButton(
                          onPressed: _busy
                              ? null
                              : () {
                                  Navigator.pushNamed(
                                    context,
                                    AppRoutes.forgetPassword,
                                    arguments: _email.text.trim(),
                                  );
                                },
                          child: Text(strings.forgetPasswordQuestion),
                        ),
                      ),
                      16.verticalSpacing,
                    ],
                    FilledButton(
                      key: const Key('submitAccount'),
                      onPressed: _busy ? null : () => _submit(),
                      child: _busy && !_usingGoogle
                          ? const SizedBox.square(
                              dimension: 23,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(create ? strings.signUp : strings.login),
                    ),
                    8.verticalSpacing,
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          create
                              ? strings.alreadyHaveAnAccount
                              : strings.dontHaveAnAccount,
                          style: context.bodyLarge,
                        ),
                        TextButton(
                          onPressed: _busy
                              ? null
                              : () {
                                  if (create) {
                                    Navigator.pop(context);
                                  } else {
                                    Navigator.pushNamed(
                                      context,
                                      AppRoutes.register,
                                    );
                                  }
                                },
                          child: Text(create ? strings.login : strings.signup),
                        ),
                      ],
                    ),
                    8.verticalSpacing,
                    Row(
                      children: [
                        const Expanded(child: Divider()),
                        12.horizontalSpacing,
                        Text(strings.or),
                        12.horizontalSpacing,
                        const Expanded(child: Divider()),
                      ],
                    ),
                    20.verticalSpacing,
                    OutlinedButton(
                      key: const Key('googleAccount'),
                      onPressed: _busy ? null : () => _submit(google: true),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (_busy && _usingGoogle)
                            const SizedBox.square(
                              dimension: 22,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          else
                            Image.asset('assets/images/google.png', width: 22),
                          10.horizontalSpacing,
                          Flexible(
                            child: Text(
                              create
                                  ? strings.signUpWithGoogle
                                  : strings.loginWithGoogle,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
