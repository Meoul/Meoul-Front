import 'package:flutter/material.dart';
import 'package:meoul/design_system/theme/extension/meoul_colors.dart';
import 'package:meoul/design_system/theme/token/color_tokens.dart';
import 'package:meoul/design_system/theme/token/typography_tokens.dart';

abstract final class MeoulTheme {
  static final light = _build(Brightness.light, ColorTokens.light);
  static final dark = _build(Brightness.dark, ColorTokens.dark);

  static const _textTheme = TextTheme(
    displayLarge: MeoulTypography.displayLarge,
    displayMedium: MeoulTypography.displayMedium,
    displaySmall: MeoulTypography.headlineBold,
    headlineLarge: MeoulTypography.headlineBold,
    headlineMedium: MeoulTypography.headlineMedium,
    headlineSmall: MeoulTypography.titleLarge,
    titleLarge: MeoulTypography.titleLarge,
    titleMedium: MeoulTypography.titleMedium,
    titleSmall: MeoulTypography.subtitle,
    bodyLarge: MeoulTypography.bodyRegular,
    bodyMedium: MeoulTypography.bodyRegular,
    bodySmall: MeoulTypography.captionRegular,
    labelLarge: MeoulTypography.bodyMedium,
    labelMedium: MeoulTypography.label,
    labelSmall: MeoulTypography.microMedium,
  );

  static ThemeData _build(Brightness brightness, MeoulColors colors) {
    return ThemeData(
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: colors.brandPrimary,
        onPrimary: colors.brandOn,
        primaryContainer: colors.brandSubtle,
        onPrimaryContainer: colors.textBrand,
        secondary: colors.brandSecondary,
        onSecondary: colors.bgSurface,
        secondaryContainer: colors.brandSecondarySubtle,
        onSecondaryContainer: colors.brandSecondary,
        error: colors.feedbackDanger,
        onError: colors.textInverse,
        surface: colors.bgSurface,
        onSurface: colors.textPrimary,
        surfaceContainer: colors.bgSunken,
        onSurfaceVariant: colors.textSecondary,
        outline: colors.borderDefault,
        outlineVariant: colors.borderSubtle,
        inverseSurface: colors.bgInverse,
        onInverseSurface: colors.textInverse,
      ),
      disabledColor: colors.textDisabled,
      fontFamily: MeoulTypography.baseFamily,
      textTheme: _textTheme.apply(
        displayColor: colors.textPrimary,
        bodyColor: colors.textPrimary,
      ),
      extensions: [colors],
    );
  }
}
