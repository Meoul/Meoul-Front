import 'package:flutter/painting.dart';

abstract final class MeoulTypography {
  static const baseFamily = 'Pretendard';
  static const numericFamily = 'Inter';

  // Figma의 행간은 글자 크기에 대한 배수로, 자간은 논리 픽셀로 환산한다.
  static const displayLarge = TextStyle(
    fontFamily: baseFamily,
    fontSize: 32,
    fontWeight: FontWeight.w700,
    height: 46 / 32,
    letterSpacing: -0.64,
  );

  static const displayMedium = TextStyle(
    fontFamily: baseFamily,
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 41 / 28,
    letterSpacing: -0.56,
  );

  static const headlineBold = TextStyle(
    fontFamily: baseFamily,
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: 35 / 24,
    letterSpacing: -0.48,
  );

  static const headlineMedium = TextStyle(
    fontFamily: baseFamily,
    fontSize: 24,
    fontWeight: FontWeight.w500,
    height: 35 / 24,
    letterSpacing: -0.48,
  );

  static const titleLarge = TextStyle(
    fontFamily: baseFamily,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    height: 29 / 20,
    letterSpacing: -0.4,
  );

  static const titleMedium = TextStyle(
    fontFamily: baseFamily,
    fontSize: 18,
    fontWeight: FontWeight.w700,
    height: 26 / 18,
    letterSpacing: -0.36,
  );

  static const subtitle = TextStyle(
    fontFamily: baseFamily,
    fontSize: 17,
    fontWeight: FontWeight.w500,
    height: 25 / 17,
    letterSpacing: -0.34,
  );

  static const buttonLabel = TextStyle(
    fontFamily: baseFamily,
    fontSize: 17,
    fontWeight: FontWeight.w700,
    height: 20 / 17,
    letterSpacing: -0.17,
  );

  static const bodyRegular = TextStyle(
    fontFamily: baseFamily,
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 22 / 15,
    letterSpacing: -0.3,
  );

  static const bodyMedium = TextStyle(
    fontFamily: baseFamily,
    fontSize: 15,
    fontWeight: FontWeight.w500,
    height: 22 / 15,
    letterSpacing: -0.3,
  );

  static const note = TextStyle(
    fontFamily: baseFamily,
    fontSize: 16,
    fontWeight: FontWeight.w300,
    height: 23 / 16,
    letterSpacing: -0.32,
  );

  static const captionRegular = TextStyle(
    fontFamily: baseFamily,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 19 / 13,
    letterSpacing: -0.26,
  );

  static const captionMedium = TextStyle(
    fontFamily: baseFamily,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    height: 19 / 13,
    letterSpacing: -0.26,
  );

  static const label = TextStyle(
    fontFamily: baseFamily,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 17 / 12,
    letterSpacing: -0.24,
  );

  static const microMedium = TextStyle(
    fontFamily: baseFamily,
    fontSize: 11,
    fontWeight: FontWeight.w500,
    height: 16 / 11,
    letterSpacing: -0.22,
  );

  static const microLight = TextStyle(
    fontFamily: baseFamily,
    fontSize: 11,
    fontWeight: FontWeight.w300,
    height: 16 / 11,
    letterSpacing: -0.22,
  );

  static const numericLarge = TextStyle(
    fontFamily: numericFamily,
    fontFeatures: [FontFeature.tabularFigures()],
    fontSize: 28,
    fontWeight: FontWeight.w600,
    height: 41 / 28,
    letterSpacing: -0.56,
  );

  static const numericSmall = TextStyle(
    fontFamily: numericFamily,
    fontFeatures: [FontFeature.tabularFigures()],
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 20 / 14,
    letterSpacing: -0.28,
  );

  static const numericBadge = TextStyle(
    fontFamily: numericFamily,
    fontFeatures: [FontFeature.tabularFigures()],
    fontSize: 11,
    fontWeight: FontWeight.w600,
    height: 14 / 11,
    letterSpacing: 0,
  );

  static const numericChip = TextStyle(
    fontFamily: numericFamily,
    fontSize: 10,
    fontWeight: FontWeight.w500,
    height: 13 / 10,
    letterSpacing: -0.22,
  );
}
