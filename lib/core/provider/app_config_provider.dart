
import 'package:flutter/material.dart';

class AppConfigProvider extends ChangeNotifier{
  ThemeMode themeMode = ThemeMode.dark;
  String locale = "en";

  void changeTheme(ThemeMode theme){
    themeMode = theme;
    notifyListeners();
  }

  void changeLanguage(String lang){
    locale = lang;
    notifyListeners();
  }

  bool get isDark => themeMode == ThemeMode.dark;
  bool get isEnglish => locale == "en";
}