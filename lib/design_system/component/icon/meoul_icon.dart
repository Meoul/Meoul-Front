import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:meoul/design_system/component/icon/meoul_icons.dart';
import 'package:meoul/design_system/theme/extension/theme_context.dart';

class MeoulIcon extends StatelessWidget {
  const MeoulIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.semanticsLabel,
  }) : assert(size == null || size >= 0);

  final MeoulIcons icon;
  final double? size;
  final Color? color;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final filter = ColorFilter.mode(
      color ?? context.colors.textPrimary,
      BlendMode.srcIn,
    );
    final dimension = size ?? icon.defaultSize;
    final path = icon.assetPath;
    if (path != null) {
      return SvgPicture.asset(
        path,
        width: dimension,
        height: dimension,
        colorFilter: filter,
        semanticsLabel: semanticsLabel,
        excludeFromSemantics: semanticsLabel == null,
      );
    }

    return Semantics(
      label: semanticsLabel,
      image: semanticsLabel != null,
      child: SizedBox.square(
        dimension: dimension,
        child: FittedBox(
          child: SizedBox.square(
            dimension: icon.defaultSize,
            child: Stack(
              children: [
                for (final layer in icon.layers)
                  Positioned(
                    left: layer.left,
                    top: layer.top,
                    child: SvgPicture.asset(
                      'assets/icons/${layer.asset}.svg',
                      colorFilter: filter,
                      excludeFromSemantics: true,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
