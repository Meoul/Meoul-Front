import 'dart:math' show pi;

import 'package:flutter/painting.dart';
import 'package:flutter/rendering.dart' show Matrix4;
import 'package:meoul/design_system/theme/token/color_tokens.dart';

abstract final class MeoulGradients {
  static const emphasis = LinearGradient(
    colors: [ColorTokens.main300, Color(0xFF_FFB468)],
  );

  static const sunsetGlow = RadialGradient(
    colors: [
      Color(0xFF_FFB066),
      Color(0xD9_FF8A5C),
      Color(0x8C_E9607E),
      Color(0xFF_2A1E2E),
    ],
    stops: [0, 0.3, 0.65, 1],
    transform: _FitEllipse(),
  );

  // 노을 팔레트의 sunset/tinted. 버튼에는 단색 토큰 buttonTinted를 쓴다.
  static const sunsetTinted = LinearGradient(
    colors: [Color(0xFF_FF8C55), Color(0xFF_FF6448), Color(0xFF_E44E74)],
  );

  static const sunsetSky = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF_1B1626),
      Color(0xFF_5A2E3E),
      Color(0xFF_E8613A),
      Color(0xFF_FFB066),
    ],
    stops: [0, 0.55, 0.8, 1],
  );

  static const glassChipBorder = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xB2_FFFFFF), Color(0x1A_FFFFFF), Color(0x4D_FFFFFF)],
    stops: [0, 0.55, 1],
  );

  static const glassButtonBorder = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0x99_FFFFFF), Color(0x0D_FFFFFF), Color(0x99_FFFFFF)],
  );

  static const glassStrongHighlight = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x0B_FFFFFF), Color(0x00_FFFFFF)],
    stops: [0, 0.6],
  );

  static const glassClearHighlight = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x0D_FFFFFF), Color(0x04_FFFFFF), Color(0x00_FFFFFF)],
    stops: [0, 0.35, 0.75],
  );

  static const tabBarReflection = SweepGradient(
    colors: [
      Color(0x66_FFFFFF),
      Color(0x00_FFFFFF),
      Color(0x66_FFFFFF),
      Color(0x00_FFFFFF),
      Color(0x66_FFFFFF),
    ],
    transform: GradientRotation(0.1194 * 2 * pi),
  );
}

// Figma의 방사형 노을은 가로와 세로가 각각 영역의 양 끝까지 닿는다.
class _FitEllipse extends GradientTransform {
  const _FitEllipse();

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    if (bounds.isEmpty || bounds.width == bounds.height) return null;
    final scaleX = bounds.width / bounds.shortestSide;
    final scaleY = bounds.height / bounds.shortestSide;
    return Matrix4.diagonal3Values(scaleX, scaleY, 1)..setTranslationRaw(
      bounds.center.dx * (1 - scaleX),
      bounds.center.dy * (1 - scaleY),
      0,
    );
  }
}
