import 'package:flutter/painting.dart';

abstract final class MeoulEffects {
  static const searchField = [
    BoxShadow(color: Color(0x0A_0E0C13), offset: Offset(0, 2), blurRadius: 8),
  ];

  static const floatingTabBar = [
    BoxShadow(color: Color(0x0F_000000), offset: Offset(0, 4), blurRadius: 20),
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
