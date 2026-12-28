import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:meoul/design_system/theme/token/effect_tokens.dart';
import 'package:meoul/design_system/theme/token/gradient_tokens.dart';
import 'package:meoul/design_system/theme/token/layout_tokens.dart';
import 'package:meoul/design_system/theme/token/radius_tokens.dart';

class GlassPanel extends StatelessWidget {
  static const outlineRadius = BorderRadius.all(
    Radius.circular(MeoulRadius.outlinedGlass),
  );

  const GlassPanel({
    super.key,
    required this.tint,
    required this.child,
    this.highlight,
    this.outlined = false,
    this.borderRadius,
    this.blurRadius,
  });

  final Color tint;
  final Gradient? highlight;
  final bool outlined;
  final BorderRadius? borderRadius;
  final double? blurRadius;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final blur =
        blurRadius ??
        (outlined
            ? MeoulEffects.chipGlassRadius
            : MeoulEffects.buttonGlassRadius);
    final radius =
        borderRadius ??
        (outlined ? outlineRadius : BorderRadius.circular(MeoulRadius.full));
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
        : MeoulGradients.glassButtonBorder;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = MeoulLayout.glassBorderWidth
      ..shader = gradient.createShader(rect);
    canvas.drawRRect(
      radius
          .toRRect(rect)
          .scaleRadii()
          .deflate(MeoulLayout.glassBorderWidth / 2),
      paint,
    );
  }

  @override
  bool shouldRepaint(_GlassRim oldDelegate) =>
      radius != oldDelegate.radius || outlined != oldDelegate.outlined;
}
