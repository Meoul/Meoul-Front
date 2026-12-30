import 'package:flutter/painting.dart';

abstract final class MeoulEffects {
  // Figma GLASS 효과의 반경. 위젯의 모서리 반경과 별개다.
  static const double buttonGlassRadius = 2;
  static const double tabBarGlassRadius = 3;
  static const double chipGlassRadius = 4;
  static const double searchGlassRadius = 3;

  static List<BoxShadow> selectedRadio(Color primary) => [
    BoxShadow(color: primary.withValues(alpha: 0.22), spreadRadius: 3),
  ];

  static const searchField = [
    BoxShadow(color: Color(0x0A_0E0C13), offset: Offset(0, 2), blurRadius: 8),
  ];

  // Figma의 배경 블러 반경 20을 ImageFilter.blur의 표준편차로 환산한다.
  static const double floatingSearchBlurSigma = 10;
  static const floatingSearchField = [
    BoxShadow(color: Color(0x1A_1A120D), offset: Offset(0, 6), blurRadius: 20),
  ];

  static const floatingTabBar = [
    BoxShadow(color: Color(0x1A_000000), offset: Offset(0, 10), blurRadius: 30),
  ];

  static const selectedSegment = [
    BoxShadow(color: Color(0x24_0D0D14), offset: Offset(0, 2), blurRadius: 8),
  ];

  static const selectedCompactSegment = [
    BoxShadow(color: Color(0x0F_0E0C13), offset: Offset(0, 2), blurRadius: 6),
  ];

  static const elevationSm = [
    BoxShadow(color: Color(0x0D_0E0C13), offset: Offset(0, 1), blurRadius: 5),
    BoxShadow(color: Color(0x0A_0E0C13), offset: Offset(0, 1), blurRadius: 2),
  ];

  static const elevationMd = [
    BoxShadow(
      color: Color(0x12_0E0C13),
      offset: Offset(0, 4),
      blurRadius: 12,
      spreadRadius: -2,
    ),
    BoxShadow(
      color: Color(0x29_0E0C13),
      offset: Offset(0, 2),
      blurRadius: 4,
      spreadRadius: -1,
    ),
  ];

  static const elevationLg = [
    BoxShadow(
      color: Color(0x1A_0E0C13),
      offset: Offset(0, 12),
      blurRadius: 28,
      spreadRadius: -6,
    ),
    BoxShadow(
      color: Color(0x5C_0E0C13),
      offset: Offset(0, 4),
      blurRadius: 10,
      spreadRadius: -2,
    ),
  ];

  static const elevationCard = [
    BoxShadow(color: Color(0x33_959DA5), offset: Offset(0, 8), blurRadius: 19),
  ];
}
