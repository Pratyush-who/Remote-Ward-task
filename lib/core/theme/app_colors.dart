import 'package:flutter/material.dart';

/// Restrained palette: warm-neutral surfaces, ink text, one indigo accent.
abstract final class AppColors {
  static const background = Color(0xFFFAFAFB);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceMuted = Color(0xFFF4F4F6);
  static const border = Color(0xFFE6E6EA);
  static const borderStrong = Color(0xFFCFCFD6);

  static const ink = Color(0xFF111114);
  static const inkSecondary = Color(0xFF55555F);
  static const inkTertiary = Color(0xFF8B8B96);

  static const accent = Color(0xFF4F46E5);
  static const accentSoft = Color(0xFFEEEDFC);

  static const success = Color(0xFF16A34A);
  static const successSoft = Color(0xFFE8F6EE);
  static const error = Color(0xFFDC2626);
  static const errorSoft = Color(0xFFFDEDED);
}
