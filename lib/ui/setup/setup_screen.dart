import 'package:evently_c21_online/core/extensions/context_extension.dart';
import 'package:evently_c21_online/core/extensions/widget_extension.dart';
import 'package:evently_c21_online/core/l10n/app_localizations.dart';
import 'package:evently_c21_online/core/provider/app_config_provider.dart';
import 'package:evently_c21_online/core/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SetupScreen extends StatelessWidget {
  const SetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppConfigProvider provider = Provider.of<AppConfigProvider>(context);
    final AppLocalizations localizations = AppLocalizations.of(context)!;

    return Scaffold(
      body: Directionality(
        textDirection: .ltr,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              spacing: 8,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Image.asset(
                    "assets/images/logo_${provider.isDark ? "dark" : "light"}.png",
                    width: context.width * 0.4,
                  ),
                ),
                Expanded(
                  child: Image.asset(
                    "assets/images/setup_${provider.isDark ? "dark" : "light"}.png",
                    height: double.infinity,
                  ),
                ),
                Text(
                  localizations.personalizeYourExperience,
                  style: context.titleMedium,
                ),
                Text(
                  localizations.setupDescription,
                  style: context.bodyLarge,
                ),
                Row(
                  children: [
                    Text(localizations.language, style: context.labelMedium),
                    const Spacer(),
                    _selectionChip(
                      isSelected: provider.isEnglish,
                      context: context,
                      onTap: () {
                        provider.changeLanguage('en');
                      },
                      child: Text(
                        localizations.english,
                        style: context.labelMedium?.copyWith(
                          color: provider.isEnglish
                              ? Colors.white
                              : context.colors.primary,
                        ),
                      ),
                    ),
                    8.horizontalSpacing,
                    _selectionChip(
                      isSelected: !provider.isEnglish,
                      context: context,
                      onTap: () {
                        provider.changeLanguage("ar");
                      },
                      child: Text(
                        localizations.arabic,
                        style: context.labelMedium?.copyWith(
                          color: !provider.isEnglish
                              ? Colors.white
                              : context.colors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Text(localizations.theme, style: context.labelMedium),
                    const Spacer(),
                    _selectionChip(
                      isSelected: !provider.isDark,
                      context: context,
                      onTap: () {
                        provider.changeTheme(ThemeMode.light);
                      },
                      child: Icon(
                        Icons.light_mode,
                        color: !provider.isDark
                            ? Colors.white
                            : context.colors.primary,
                      ),
                    ),
                    8.horizontalSpacing,
                    _selectionChip(
                      isSelected: provider.isDark,
                      onTap: () {
                        provider.changeTheme(ThemeMode.dark);
                      },
                      context: context,
                      child: Icon(
                        Icons.dark_mode,
                        color: provider.isDark
                            ? Colors.white
                            : context.colors.primary,
                      ),
                    ),
                  ],
                ),
                FilledButton(
                  onPressed: () {
                    Navigator.pushReplacementNamed(context, AppRoutes.onboarding);
                  },
                  child: Text(localizations.letsStart),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _selectionChip({
    required Widget child,
    required bool isSelected,
    required VoidCallback onTap,
    required BuildContext context,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? context.colors.primary : Colors.transparent,
          border: Border.all(width: 1, color: context.colors.primary),
          borderRadius: BorderRadius.circular(8),
        ),
        child: child,
      ),
    );
  }
}
