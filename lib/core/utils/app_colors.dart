import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color _greenPrimary = Color(0xFF15B86C);
  static const Color _redError = Color(0xFFE53935);

  static const Color _backgroundDark = Color(0xFF181818);
  static const Color _surfaceDark = Color(0xFF282828);
  static const Color _onBackgroundDark = Color(0xFFFFFFFF);
  static const Color _lightGreyDark = Color(0xFFC6C6C6);
  static const Color _mediumGreyDark = Color(0xFF6C6C6C);
  static const Color _borderGreyDark = Color(0xFF6D6D6D);
  static const Color _darkGreyDark = Color(0xFFA0A0A0);

  static const Color _backgroundLight = Color(0xFFF6F7F9);
  static const Color _surfaceLight = Color(0xFFFFFFFF);
  static const Color _onBackgroundLight = Color(0xFF161F1B);
  static const Color _lightGreyLight = Color(0xFF3A4540);
  static const Color _mediumGreyLight = Color(0xFF9E9E9E);
  static const Color _borderGreyLight = Color(0xFFD1D9D5);
  static const Color _darkGreyLight = Color(0xFF6A6A6A);
}

class AppColorScheme extends ThemeExtension<AppColorScheme> {
  final Color primary;
  final Color error;
  final Color background;
  final Color surface;

  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color textHint;
  final Color textSpanNormal;
  final Color textAction;

  final Color iconPrimary;
  final Color iconSecondary;
  final Color iconMuted;

  final Color border;
  final Color borderDisabled;
  final Color activeTrack;
  final Color inactiveTrack;
  final Color progressBackground;

  const AppColorScheme({
    required this.primary,
    required this.error,
    required this.background,
    required this.surface,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.textHint,
    required this.textSpanNormal,
    required this.textAction,
    required this.iconPrimary,
    required this.iconSecondary,
    required this.iconMuted,
    required this.border,
    required this.borderDisabled,
    required this.activeTrack,
    required this.inactiveTrack,
    required this.progressBackground,
  });

  static const dark = AppColorScheme(
    primary: AppColors._greenPrimary,
    error: AppColors._redError,
    background: AppColors._backgroundDark,
    surface: AppColors._surfaceDark,
    textPrimary: AppColors._onBackgroundDark,
    textSecondary: AppColors._lightGreyDark,
    textMuted: AppColors._darkGreyDark,
    textHint: AppColors._mediumGreyDark,
    textSpanNormal: AppColors._darkGreyDark,
    textAction: AppColors._greenPrimary,
    iconPrimary: AppColors._onBackgroundDark,
    iconSecondary: AppColors._mediumGreyDark,
    iconMuted: AppColors._darkGreyDark,
    border: AppColors._borderGreyDark,
    borderDisabled: AppColors._darkGreyDark,
    activeTrack: AppColors._greenPrimary,
    inactiveTrack: AppColors._mediumGreyDark,
    progressBackground: AppColors._borderGreyDark,
  );

  static const light = AppColorScheme(
    primary: AppColors._greenPrimary,
    error: AppColors._redError,
    background: AppColors._backgroundLight,
    surface: AppColors._surfaceLight,
    textPrimary: AppColors._onBackgroundLight,
    textSecondary: AppColors._lightGreyLight,
    textMuted: AppColors._darkGreyLight,
    textHint: AppColors._mediumGreyLight,
    textSpanNormal: AppColors._darkGreyLight,
    textAction: AppColors._greenPrimary,
    iconPrimary: AppColors._onBackgroundLight,
    iconSecondary: AppColors._mediumGreyLight,
    iconMuted: AppColors._darkGreyLight,
    border: AppColors._borderGreyLight,
    borderDisabled: AppColors._darkGreyLight,
    activeTrack: AppColors._greenPrimary,
    inactiveTrack: AppColors._mediumGreyLight,
    progressBackground: AppColors._borderGreyLight,
  );

  @override
  ThemeExtension<AppColorScheme> copyWith() => this;

  @override
  ThemeExtension<AppColorScheme> lerp(
    ThemeExtension<AppColorScheme>? other,
    double t,
  ) {
    if (other is! AppColorScheme) return this;
    return AppColorScheme(
      primary: Color.lerp(primary, other.primary, t)!,
      error: Color.lerp(error, other.error, t)!,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      textHint: Color.lerp(textHint, other.textHint, t)!,
      textSpanNormal: Color.lerp(textSpanNormal, other.textSpanNormal, t)!,
      textAction: Color.lerp(textAction, other.textAction, t)!,
      iconPrimary: Color.lerp(iconPrimary, other.iconPrimary, t)!,
      iconSecondary: Color.lerp(iconSecondary, other.iconSecondary, t)!,
      iconMuted: Color.lerp(iconMuted, other.iconMuted, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderDisabled: Color.lerp(borderDisabled, other.borderDisabled, t)!,
      activeTrack: Color.lerp(activeTrack, other.activeTrack, t)!,
      inactiveTrack: Color.lerp(inactiveTrack, other.inactiveTrack, t)!,
      progressBackground: Color.lerp(
        progressBackground,
        other.progressBackground,
        t,
      )!,
    );
  }
}

extension AppColorSchemeX on BuildContext {
  AppColorScheme get color => Theme.of(this).extension<AppColorScheme>()!;
}
