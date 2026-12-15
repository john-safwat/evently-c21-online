import 'package:evently_c21_online/core/provider/app_config_provider.dart';
import 'package:evently_c21_online/core/routes/app_routes.dart';
import 'package:evently_c21_online/data/firebase/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;
      if (AuthService.isUserLoggedIn()) {
        Navigator.pushReplacementNamed(context, AppRoutes.home);
      } else {
        final done = context.read<AppConfigProvider>().tourCompleted;
        Navigator.pushReplacementNamed(
          context,
          done ? AppRoutes.login : AppRoutes.setup,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    AppConfigProvider appConfigProvider = Provider.of<AppConfigProvider>(
      context,
    );
    Size size = MediaQuery.of(context).size;
    return Scaffold(
      body: Center(
        child: SafeArea(
          child: Column(
            mainAxisAlignment: .center,
            children: <Widget>[
              Expanded(
                child: Center(
                  child: Image.asset(
                    "assets/images/logo_${appConfigProvider.isDark ? "dark" : "light"}.png",
                    width: size.width * 0.6,
                  ),
                ),
              ),
              Image.asset(
                "assets/images/branding_${appConfigProvider.isDark ? "dark" : "light"}.png",
                width: size.width * 0.6,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
