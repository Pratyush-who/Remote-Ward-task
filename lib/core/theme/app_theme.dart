import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/app_constants.dart';
import 'app_colors.dart';

abstract final class AppTheme {
  static TextTheme _textTheme() {
    TextStyle s(double size, FontWeight w, {double? ls, double? h, Color? c}) =>
        TextStyle(
          fontSize: size,
          fontWeight: w,
          letterSpacing: ls,
          height: h,
          color: c ?? AppColors.ink,
        );
    return TextTheme(
      displaySmall: s(32, FontWeight.w700, ls: -1.0, h: 1.15),
      headlineMedium: s(28, FontWeight.w700, ls: -0.8, h: 1.2),
      headlineSmall: s(22, FontWeight.w700, ls: -0.5, h: 1.25),
      titleLarge: s(18, FontWeight.w600, ls: -0.3),
      titleMedium: s(16, FontWeight.w600, ls: -0.2),
      titleSmall: s(14, FontWeight.w600, ls: -0.1),
      bodyLarge: s(16, FontWeight.w400, h: 1.5, c: AppColors.inkSecondary),
      bodyMedium: s(14, FontWeight.w400, h: 1.5, c: AppColors.inkSecondary),
      bodySmall: s(12, FontWeight.w400, h: 1.4, c: AppColors.inkTertiary),
      labelLarge: s(15, FontWeight.w600, ls: -0.1),
      labelMedium: s(12, FontWeight.w600, ls: 0.2, c: AppColors.inkSecondary),
      labelSmall: s(11, FontWeight.w600, ls: 0.6, c: AppColors.inkTertiary),
    );
  }

  static OutlineInputBorder _border(Color c, [double w = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: BorderSide(color: c, width: w),
      );

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.accent,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.ink,
      onPrimary: Colors.white,
      secondary: AppColors.accent,
      surface: AppColors.surface,
      onSurface: AppColors.ink,
      error: AppColors.error,
      outline: AppColors.border,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.background,
      textTheme: _textTheme(),
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        hintStyle: const TextStyle(color: AppColors.inkTertiary, fontSize: 15),
        errorStyle: const TextStyle(color: AppColors.error, fontSize: 12),
        border: _border(AppColors.border),
        enabledBorder: _border(AppColors.border),
        focusedBorder: _border(AppColors.accent, 1.5),
        errorBorder: _border(AppColors.error),
        focusedErrorBorder: _border(AppColors.error, 1.5),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.ink,
        contentTextStyle: const TextStyle(color: Colors.white, fontSize: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
      }),
    );
  }
}
