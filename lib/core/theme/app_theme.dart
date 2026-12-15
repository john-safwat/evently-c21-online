import 'package:evently_c21_online/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

class AppTheme {
  AppColors appColors;

  AppTheme(this.appColors);

  ThemeData get theme => ThemeData(
    colorScheme: appColors.toColorScheme(),
    scaffoldBackgroundColor: appColors.surface,
    appBarTheme: AppBarThemeData(
      centerTitle: true,
      backgroundColor: Colors.transparent,
      foregroundColor: appColors.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: appColors.inputBackground,
      selectedItemColor: appColors.primary,
      unselectedItemColor: appColors.disable,
      type: BottomNavigationBarType.fixed,
      elevation: 8,
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: appColors.primary,
      foregroundColor: appColors.onPrimary,
      shape: const CircleBorder(),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: appColors.primary,
        foregroundColor: appColors.onPrimary,
        textStyle: TextStyle(fontFamily: "Roboto", fontWeight: .bold, fontSize: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        padding: EdgeInsets.all(16),
        minimumSize: Size(double.infinity, 56),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: appColors.inputBackground,
      contentPadding: EdgeInsets.all(16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: appColors.stroke, width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: appColors.stroke, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: appColors.stroke, width: 1),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: appColors.error, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: appColors.error, width: 1),
      ),
      prefixIconColor: appColors.disable,
      suffixIconColor: appColors.disable,
      hintStyle: TextStyle(color: appColors.secondaryText, fontSize: 16),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: appColors.surface,
        foregroundColor: appColors.primary,
        textStyle: TextStyle(fontFamily: "Roboto", fontWeight: .bold, fontSize: 20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(width: 1, color: appColors.stroke),
        ),
        padding: EdgeInsets.all(16),
        minimumSize: Size(double.infinity, 56),
      ),
    ),
    textTheme: TextTheme(
      titleLarge: TextStyle(
        fontSize: 24,
        color: appColors.secondaryText,
        fontWeight: .bold,
      ),
      titleMedium: TextStyle(
        fontSize: 22,
        color: appColors.secondaryText,
        fontWeight: .bold,
      ),
      titleSmall: TextStyle(
        fontSize: 20,
        color: appColors.secondaryText,
        fontWeight: .bold,
      ),
      labelLarge: TextStyle(fontSize: 22, color: appColors.secondaryText),
      labelMedium: TextStyle(fontSize: 20, color: appColors.secondaryText),
      labelSmall: TextStyle(fontSize: 18, color: appColors.secondaryText),
      bodyLarge: TextStyle(fontSize: 16, color: appColors.secondaryText),
      bodyMedium: TextStyle(fontSize: 14, color: appColors.secondaryText),
      bodySmall: TextStyle(fontSize: 12, color: appColors.secondaryText),
    ),
  );
}
