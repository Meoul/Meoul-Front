import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:meoul/design_system/theme/token/effect_tokens.dart';
import 'package:meoul/design_system/theme/token/gradient_tokens.dart';
import 'package:meoul/design_system/theme/token/radius_tokens.dart';

/// 포롱의 버튼 유리 효과를 배경 블러와 가장자리 반사광으로 표현한다.
class ButtonGlass extends StatelessWidget {
  static const outlineRadius = BorderRadius.all(Radius.circular(18));

  const ButtonGlass({
    super.key,
    required this.tint,
    required this.child,
    this.highlight,
    this.outlined = false,
  });

  final Color tint;
  final Gradient? highlight;
  final bool outlined;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final blur = outlined
        ? MeoulEffects.chipGlassRadius
        : MeoulEffects.buttonGlassRadius;
    final radius = outlined
        ? outlineRadius
        : BorderRadius.circular(MeoulRadius.full);
    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: CustomPaint(
          foregroundPainter: _GlassRim(radius, outlined),
          child: ColoredBox(
            color: tint,
            child: highlight == null
                ? child
                : DecoratedBox(
                    decoration: BoxDecoration(gradient: highlight),
                    child: child,
                  ),
          ),
        ),
      ),
    );
  }
}

class _GlassRim extends CustomPainter {
  const _GlassRim(this.radius, this.outlined);

  final BorderRadius radius;
  final bool outlined;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final gradient = outlined
        ? MeoulGradients.glassChipBorder
        : const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0x99_FFFFFF),
              Color(0x0D_FFFFFF),
              Color(0x99_FFFFFF),
            ],
          );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..shader = gradient.createShader(rect);
    canvas.drawRRect(radius.toRRect(rect).scaleRadii().deflate(0.5), paint);
  }

  @override
  bool shouldRepaint(_GlassRim oldDelegate) =>
      radius != oldDelegate.radius || outlined != oldDelegate.outlined;
}
