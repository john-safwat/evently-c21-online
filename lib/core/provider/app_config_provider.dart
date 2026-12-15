import 'package:evently_c21_online/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppConfigProvider extends ChangeNotifier {
  AppConfigProvider([this._preferences]) {
    final prefs = _preferences;
    locale = prefs?.getString('locale') == 'ar' ? 'ar' : 'en';
    themeMode = (prefs?.getBool('dark') ?? true)
        ? ThemeMode.dark
        : ThemeMode.light;
    tourCompleted = prefs?.getBool('tourCompleted') ?? false;
  }

  final SharedPreferences? _preferences;
  late ThemeMode themeMode;
  late String locale;
  late bool tourCompleted;
  AppColors get appColors => isDark ? DarkColors() : LightColors();
  bool get isDark => themeMode == ThemeMode.dark;
  bool get isEnglish => locale == 'en';

  void changeTheme(ThemeMode theme) {
    themeMode = theme;
    _preferences?.setBool('dark', isDark);
    notifyListeners();
  }

  void changeLanguage(String lang) {
    locale = lang;
    _preferences?.setString('locale', lang);
    notifyListeners();
  }

  void completeTour() {
    tourCompleted = true;
    _preferences?.setBool('tourCompleted', true);
  }
}
