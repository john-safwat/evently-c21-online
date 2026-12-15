import 'package:evently_c21_online/core/extensions/context_extension.dart';
import 'package:evently_c21_online/core/provider/app_config_provider.dart';
import 'package:evently_c21_online/core/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SetupScreen extends StatelessWidget {
  const SetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final config = context.watch<AppConfigProvider>();
    final text = context.localizations;
    final mode = config.isDark ? 'dark' : 'light';
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Image.asset(
                      'assets/images/logo_$mode.png',
                      width: 154,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Image.asset(
                    'assets/images/setup_$mode.png',
                    height: (context.height * .34).clamp(138.0, 322.0),
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    text.personalizeYourExperience,
                    style: context.titleMedium?.copyWith(
                      color: context.colors.primary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(text.setupDescription, style: context.bodyLarge),
                  const SizedBox(height: 20),
                  _option(
                    context,
                    text.language,
                    SegmentedButton<String>(
                      showSelectedIcon: false,
                      segments: [
                        ButtonSegment(value: 'en', label: Text(text.english)),
                        ButtonSegment(value: 'ar', label: Text(text.arabic)),
                      ],
                      selected: {config.locale},
                      onSelectionChanged: (s) => config.changeLanguage(s.first),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _option(
                    context,
                    text.theme,
                    SegmentedButton<ThemeMode>(
                      showSelectedIcon: false,
                      segments: [
                        ButtonSegment(
                          value: ThemeMode.light,
                          icon: const Icon(Icons.light_mode_outlined),
                          tooltip: text.lightTheme,
                        ),
                        ButtonSegment(
                          value: ThemeMode.dark,
                          icon: const Icon(Icons.dark_mode_outlined),
                          tooltip: text.darkTheme,
                        ),
                      ],
                      selected: {config.themeMode},
                      onSelectionChanged: (s) => config.changeTheme(s.first),
                    ),
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    key: const Key('startTour'),
                    onPressed: () =>
                        Navigator.pushNamed(context, AppRoutes.onboarding),
                    child: Text(text.letsStart),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _option(BuildContext context, String label, Widget control) {
    return Wrap(
      spacing: 10,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          label,
          style: context.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
        control,
      ],
    );
  }
}
