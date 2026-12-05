
import 'package:evently_c21_online/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

class AppConfigProvider extends ChangeNotifier{
  ThemeMode themeMode = ThemeMode.dark;
  String locale = "en";
  AppColors appColors = DarkColors();

  void changeTheme(ThemeMode theme){
    themeMode = theme;
    if(isDark){
      appColors = DarkColors();
    }else {
      appColors = LightColors();
    }
    notifyListeners();
  }

  void changeLanguage(String lang){
    locale = lang;
    notifyListeners();
  }

  bool get isDark => themeMode == ThemeMode.dark;
  bool get isEnglish => locale == "en";
}