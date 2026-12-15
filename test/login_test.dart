import 'dart:async';

import 'package:evently_c21_online/core/l10n/app_localizations.dart';
import 'package:evently_c21_online/core/provider/app_config_provider.dart';
import 'package:evently_c21_online/core/routes/app_routes.dart';
import 'package:evently_c21_online/core/theme/app_colors.dart';
import 'package:evently_c21_online/core/theme/app_theme.dart';
import 'package:evently_c21_online/ui/forget_password/forget_password_screen.dart';
import 'package:evently_c21_online/ui/login/login_screen.dart';
import 'package:evently_c21_online/ui/register/register_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

Future<void> _openLogin(
  WidgetTester tester, {
  Future<void> Function(String, String)? signIn,
  Future<bool> Function()? google,
  Future<void> Function(String)? reset,
  bool arabic = false,
}) async {
  final provider = AppConfigProvider();
  provider.changeLanguage(arabic ? 'ar' : 'en');
  provider.changeTheme(arabic ? ThemeMode.dark : ThemeMode.light);
  await tester.pumpWidget(
    ChangeNotifierProvider(
      create: (_) => provider,
      child: MaterialApp(
        theme: AppTheme(LightColors()).theme,
        darkTheme: AppTheme(DarkColors()).theme,
        themeMode: provider.themeMode,
        locale: Locale(provider.locale),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: LoginScreen(
          signIn: signIn ?? (_, _) async => fail('Unexpected email sign-in'),
          googleSignIn: google ?? () async => fail('Unexpected Google sign-in'),
        ),
        routes: {
          AppRoutes.register: (_) => const RegisterScreen(),
          AppRoutes.forgetPassword: (_) => ForgetPasswordScreen(
            resetPassword:
                reset ?? (_) async => fail('Unexpected password reset'),
          ),
          AppRoutes.home: (_) => const Scaffold(body: Text('Signed in')),
        },
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  final email = find.byKey(const Key('accountEmail'));
  final password = find.byKey(const Key('accountPassword'));
  final submit = find.byKey(const Key('submitAccount'));
  final google = find.byKey(const Key('googleAccount'));

  testWidgets('Invalid email blocks sign-in and password visibility toggles', (
    tester,
  ) async {
    var calls = 0;
    await _openLogin(
      tester,
      signIn: (_, _) async {
        calls++;
      },
    );
    await tester.enterText(email, 'invalid');
    await tester.enterText(password, 'password');
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email'), findsOneWidget);
    expect(calls, 0);
    final field = find.descendant(
      of: password,
      matching: find.byType(EditableText),
    );
    expect(tester.widget<EditableText>(field).obscureText, isTrue);
    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(tester.widget<EditableText>(field).obscureText, isFalse);
  });

  testWidgets(
    'Trims only email, prevents repeated submits and clears auth stack',
    (tester) async {
      final pending = Completer<void>();
      final requests = <(String, String)>[];
      await _openLogin(
        tester,
        signIn: (address, secret) {
          requests.add((address, secret));
          return pending.future;
        },
      );
      await tester.enterText(email, '  learner@example.org ');
      await tester.enterText(password, ' existing secret ');
      await tester.tap(submit);
      await tester.pump();
      expect(tester.widget<FilledButton>(submit).onPressed, isNull);
      expect(requests, [('learner@example.org', ' existing secret ')]);
      pending.complete();
      await tester.pumpAndSettle();
      expect(find.text('Signed in'), findsOneWidget);
      expect(Navigator.canPop(tester.element(find.text('Signed in'))), isFalse);
    },
  );

  testWidgets('Localizes Firebase errors and restores the submit button', (
    tester,
  ) async {
    await _openLogin(
      tester,
      signIn: (_, _) async {
        throw FirebaseAuthException(
          code: 'invalid-credential',
          message: 'raw error',
        );
      },
    );
    await tester.enterText(email, 'learner@example.org');
    await tester.enterText(password, 'wrong');
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(
      find.text('Check your email and password and try again.'),
      findsOneWidget,
    );
    expect(find.textContaining('raw error'), findsNothing);
    expect(tester.widget<FilledButton>(submit).onPressed, isNotNull);
    expect(find.text('Signed in'), findsNothing);
  });

  testWidgets(
    'Cancelled Google selection stays on login, successful retry opens home',
    (tester) async {
      var tries = 0;
      await _openLogin(tester, google: () async => ++tries == 2);
      await tester.ensureVisible(google);
      await tester.pumpAndSettle();
      await tester.tap(google);
      await tester.pumpAndSettle();
      expect(find.text('Signed in'), findsNothing);
      await tester.tap(google);
      await tester.pumpAndSettle();
      expect(find.text('Signed in'), findsOneWidget);
      expect(tries, 2);
    },
  );

  testWidgets(
    'Password reset reuses the entered email without revealing account status',
    (tester) async {
      final sent = <String>[];
      await _openLogin(
        tester,
        reset: (value) async {
          sent.add(value);
        },
      );
      await tester.enterText(email, ' learner@example.org ');
      final strings = AppLocalizations.of(tester.element(email))!;
      await tester.tap(find.text(strings.forgetPasswordQuestion));
      await tester.pumpAndSettle();
      final resetEmail = tester.widget<TextFormField>(
        find.byKey(const Key('resetEmail')),
      );
      expect(resetEmail.controller?.text, 'learner@example.org');
      await tester.tap(find.text(strings.resetPassword));
      await tester.pumpAndSettle();
      expect(sent, ['learner@example.org']);
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(
        find.textContaining('If this email is registered'),
        findsOneWidget,
      );
    },
  );

  testWidgets('A late sign-in response never navigates after disposal', (
    tester,
  ) async {
    final pending = Completer<void>();
    await _openLogin(tester, signIn: (_, _) => pending.future);
    await tester.enterText(email, 'learner@example.org');
    await tester.enterText(password, 'a password');
    await tester.tap(submit);
    await tester.pumpWidget(const SizedBox());
    pending.complete();
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Narrow Arabic login and registration stay scrollable and start blank',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 568));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await _openLogin(tester, arabic: true);
      expect(Directionality.of(tester.element(email)), TextDirection.rtl);
      await tester.ensureVisible(google);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final signUp = find.text('إنشاء حساب');
      await tester.ensureVisible(signUp);
      await tester.tap(signUp);
      await tester.pumpAndSettle();
      expect(find.byType(RegisterScreen), findsOneWidget);
      expect(tester.widget<TextFormField>(email).controller?.text, isEmpty);
      expect(tester.widget<TextFormField>(password).controller?.text, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );
}
