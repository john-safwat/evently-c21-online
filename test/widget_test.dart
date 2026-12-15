import 'package:evently_c21_online/core/l10n/app_localizations.dart';
import 'package:evently_c21_online/core/provider/app_config_provider.dart';
import 'package:evently_c21_online/core/routes/app_routes.dart';
import 'package:evently_c21_online/core/theme/app_colors.dart';
import 'package:evently_c21_online/core/theme/app_theme.dart';
import 'package:evently_c21_online/ui/onboarding/onboarding_screen.dart';
import 'package:evently_c21_online/ui/setup/setup_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  Future<AppConfigProvider> openSetup(WidgetTester tester) async {
    final config = AppConfigProvider(await SharedPreferences.getInstance());
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => config,
        child: Consumer<AppConfigProvider>(
          builder: (_, state, _) => MaterialApp(
            locale: Locale(state.locale),
            themeMode: state.themeMode,
            theme: AppTheme(LightColors()).theme,
            darkTheme: AppTheme(DarkColors()).theme,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const SetupScreen(),
            routes: {
              AppRoutes.onboarding: (_) => const OnboardingScreen(),
              AppRoutes.login: (_) => const Scaffold(body: Text('Sign in')),
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return config;
  }

  Future<void> tap(WidgetTester tester, String name) async {
    final button = find.byKey(Key(name));
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  testWidgets('Tour can be swiped, reversed and finished', (tester) async {
    final state = await openSetup(tester);
    await tap(tester, 'startTour');
    expect(find.text('Find events that inspire you'), findsOneWidget);
    await tester.drag(find.byType(PageView), const Offset(-490, 0));
    await tester.pumpAndSettle();
    expect(find.text('Plan your next event'), findsOneWidget);
    await tap(tester, 'tourBack');
    expect(find.text('Find events that inspire you'), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      await tap(tester, 'tourNext');
    }
    expect(state.tourCompleted, isTrue);
    expect(Navigator.canPop(tester.element(find.text('Sign in'))), isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Narrow Arabic setup saves preferences on skip', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 568));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await openSetup(tester);
    await tester.ensureVisible(find.text('Arabic'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Arabic'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byIcon(Icons.light_mode_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.light_mode_outlined));
    await tester.pumpAndSettle();
    await tap(tester, 'startTour');
    expect(
      Directionality.of(tester.element(find.byType(PageView))),
      TextDirection.rtl,
    );
    await tap(tester, 'skipTour');
    final saved = AppConfigProvider(await SharedPreferences.getInstance());
    expect(saved.locale, 'ar');
    expect(saved.isDark, isFalse);
    expect(saved.tourCompleted, isTrue);
    expect(find.text('Sign in'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Back to personalization leaves tour incomplete', (tester) async {
    final state = await openSetup(tester);
    await tap(tester, 'startTour');
    await tap(tester, 'tourBack');
    expect(find.byType(SetupScreen), findsOneWidget);
    expect(state.tourCompleted, isFalse);
  });
}
