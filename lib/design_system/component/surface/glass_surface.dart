import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:meoul/design_system/theme/extension/theme_context.dart';
import 'package:meoul/design_system/theme/token/effect_tokens.dart';
import 'package:meoul/design_system/theme/token/gradient_tokens.dart';

/// 플로팅 탭 바의 유리 굴절은 배경 블러와 테두리 반사광으로 근사한다.
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.tint,
    required this.outerRim,
    required this.solid,
    required this.child,
  });

  final Color tint;
  final bool outerRim;
  final bool solid;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    const blur = MeoulEffects.tabBarGlassRadius;
    final surface = ColoredBox(color: tint, child: child);
    return CustomPaint(
      foregroundPainter: _TabBarRim(
        outerRim,
        shadow: !solid,
        borderColor: context.colors.tabBarBorder,
      ),
      child: ClipPath(
        clipper: const ShapeBorderClipper(shape: StadiumBorder()),
        // 불투명한 배경에서는 뒤쪽의 블러가 보이지 않는다.
        child: solid
            ? surface
            : BackdropFilter(
                filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
                child: surface,
              ),
      ),
    );
  }
}

class _TabBarRim extends CustomPainter {
  const _TabBarRim(
    this.outside, {
    required this.shadow,
    required this.borderColor,
  });

  final bool outside;
  final bool shadow;
  final Color borderColor;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    const shape = StadiumBorder();
    if (shadow) {
      // 반투명 탭 바 안으로 자신의 그림자가 비치지 않게 바깥만 그린다.
      canvas.save();
      canvas.clipPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(canvas.getLocalClipBounds())
          ..addPath(shape.getOuterPath(bounds), Offset.zero),
      );
      for (final effect in MeoulEffects.floatingTabBar) {
        final rect = bounds.shift(effect.offset).inflate(effect.spreadRadius);
        canvas.drawPath(shape.getOuterPath(rect), effect.toPaint());
      }
      canvas.restore();
    }
    final path = shape.getOuterPath(bounds.inflate(outside ? 0.5 : -0.5));
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = borderColor;
    if (outside) {
      paint.shader = MeoulGradients.tabBarReflection.createShader(bounds);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_TabBarRim oldDelegate) =>
      outside != oldDelegate.outside ||
      shadow != oldDelegate.shadow ||
      borderColor != oldDelegate.borderColor;
}
