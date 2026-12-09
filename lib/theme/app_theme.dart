import 'package:flutter/material.dart';

/// Colours sampled from the UI prototype.
class AppColors {
  static const backgroundTop = Color(0xFF0B2345);
  static const backgroundBottom = Color(0xFF17356B);
  static const card = Color(0xFF29426A);
  static const cardBorder = Color(0xFF3E5A85);
  static const input = Color(0xFF2B4469);
  static const navBar = Color(0xFF0C264A);
  static const track = Color(0xFF1E3A63);
  static const accent = Color(0xFF01C3CC);
  static const onAccent = Color(0xFF0B2345);
  static const textSecondary = Color(0xFFB7C4D9);
  static const danger = Color(0xFFFF5A6E);
  static const warning = Color(0xFFFFB547);
  static const safe = Color(0xFF3DDC97);
}

ThemeData buildAppTheme() {
  const scheme = ColorScheme.dark(
    primary: AppColors.accent,
    onPrimary: AppColors.onAccent,
    secondary: AppColors.accent,
    onSecondary: AppColors.onAccent,
    surface: AppColors.card,
    onSurface: Colors.white,
    error: AppColors.danger,
  );
  final base = ThemeData(useMaterial3: true, colorScheme: scheme);
  final buttonShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(14),
  );
  const buttonText = TextStyle(fontSize: 16, fontWeight: FontWeight.w600);
  OutlineInputBorder inputBorder(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: width),
      );

  return base.copyWith(
    scaffoldBackgroundColor: AppColors.backgroundTop,
    textTheme: base.textTheme.apply(
      bodyColor: Colors.white,
      displayColor: Colors.white,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.input,
      hintStyle: const TextStyle(color: AppColors.textSecondary),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: inputBorder(AppColors.cardBorder),
      enabledBorder: inputBorder(AppColors.cardBorder),
      focusedBorder: inputBorder(AppColors.accent, 1.5),
      errorBorder: inputBorder(AppColors.danger),
      focusedErrorBorder: inputBorder(AppColors.danger, 1.5),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.onAccent,
        minimumSize: const Size.fromHeight(52),
        shape: buttonShape,
        textStyle: buttonText,
        elevation: 0,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        shape: buttonShape,
        side: const BorderSide(color: Colors.white, width: 1.5),
        textStyle: buttonText,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: AppColors.accent),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    dialogTheme: const DialogThemeData(backgroundColor: AppColors.card),
  );
}
