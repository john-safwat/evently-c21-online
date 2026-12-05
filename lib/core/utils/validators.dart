import 'package:evently_c21_online/core/extensions/context_extension.dart';
import 'package:flutter/material.dart';

class Validators {
  Validators._();

  static final RegExp _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  static final RegExp _strongPasswordRegex = RegExp(
    r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&_\-#]).{8,}$',
  );

  static String? validateName(String? input, BuildContext context) {
    final trimmed = input?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return context.localizations.enterYourName;
    }
    if (trimmed.length < 3) {
      return context.localizations.enterValidName;
    }
    return null;
  }

  static String? validateEmail(String? input, BuildContext context) {
    final trimmed = input?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return context.localizations.enterYourEmail;
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return context.localizations.enterValidEmail;
    }
    return null;
  }

  static String? validatePassword(String? input, BuildContext context) {
    if (input == null || input.isEmpty) {
      return context.localizations.enterYourPassword;
    }
    if (input.length < 8) {
      return context.localizations.passwordTooShort;
    }
    if (!_strongPasswordRegex.hasMatch(input)) {
      return context.localizations.passwordWeak;
    }
    return null;
  }

  static String? validateConfirmPassword(
    String? input,
    String password,
    BuildContext context,
  ) {
    if (input == null || input.isEmpty) {
      return context.localizations.confirmYourPassword;
    }
    if (input != password) {
      return context.localizations.passwordsDoNotMatch;
    }
    return null;
  }

  static String? validateEventTitle(String? input, BuildContext context) {
    final trimmed = input?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return context.localizations.enterEventTitle;
    }
    if (trimmed.length < 3) {
      return context.localizations.eventTitleTooShort;
    }
    return null;
  }

  static String? validateEventDescription(String? input, BuildContext context) {
    final trimmed = input?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return context.localizations.enterEventDescription;
    }
    if (trimmed.length < 10) {
      return context.localizations.eventDescriptionTooShort;
    }
    return null;
  }
}
