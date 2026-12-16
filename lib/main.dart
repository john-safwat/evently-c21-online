import 'package:evently_c21_online/core/l10n/app_localizations.dart';
import 'package:evently_c21_online/core/provider/app_config_provider.dart';
import 'package:evently_c21_online/core/routes/app_routes.dart';
import 'package:evently_c21_online/core/theme/app_colors.dart';
import 'package:evently_c21_online/core/theme/app_theme.dart';
import 'package:evently_c21_online/firebase_options.dart';
import 'package:evently_c21_online/ui/event_details/event_details_screen.dart';
import 'package:evently_c21_online/ui/event_management/event_management_screen.dart';
import 'package:evently_c21_online/ui/forget_password/forget_password_screen.dart';
import 'package:evently_c21_online/ui/home/home_screen.dart';
import 'package:evently_c21_online/ui/login/login_screen.dart';
import 'package:evently_c21_online/ui/onboarding/onboarding_screen.dart';
import 'package:evently_c21_online/ui/register/register_screen.dart';
import 'package:evently_c21_online/ui/setup/setup_screen.dart';
import 'package:evently_c21_online/ui/splash/splash_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AppConfigProvider>(
      create: (context) => AppConfigProvider(),
      child: Consumer<AppConfigProvider>(
        builder: (context, provider, _) => MaterialApp(
          title: 'Flutter Demo',
          themeMode: provider.themeMode,
          theme: AppTheme(LightColors()).theme,
          darkTheme: AppTheme(DarkColors()).theme,
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          locale: Locale(provider.locale),
          supportedLocales: AppLocalizations.supportedLocales,
          routes: {
            AppRoutes.splash: (_) => SplashScreen(),
            AppRoutes.setup: (_) => SetupScreen(),
            AppRoutes.onboarding: (_) => OnboardingScreen(),
            AppRoutes.login: (_) => LoginScreen(),
            AppRoutes.register: (_) => RegisterScreen(),
            AppRoutes.forgetPassword: (_) => ForgetPasswordScreen(),
            AppRoutes.home: (_) => HomeScreen(),
            AppRoutes.eventManagement: (_) => EventManagementScreen(),
            AppRoutes.eventDetails: (_) => EventDetailsScreen(),
          },
          initialRoute: AppRoutes.splash,
        ),
      ),
    );
  }
}
