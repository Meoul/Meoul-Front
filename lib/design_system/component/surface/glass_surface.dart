import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:meoul/design_system/theme/extension/theme_context.dart';

/// 버튼과 플로팅 탭 바가 공유하는 유리 표면. 굴절은 블러와 상단 반사광으로 근사한다.
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.borderRadius,
    required this.child,
  });

  final BorderRadius borderRadius;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tint = colors.glassTint.withValues(alpha: 0.7);
    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 1, sigmaY: 1),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: borderRadius,
            border: Border.all(color: colors.glassEdge.withValues(alpha: 0.6)),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color.alphaBlend(colors.brandOn.withValues(alpha: 0.35), tint),
                tint,
              ],
              stops: const [0, 0.04],
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}
