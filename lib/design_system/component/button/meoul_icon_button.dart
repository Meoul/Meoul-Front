import 'package:flutter/material.dart';
import 'package:meoul/design_system/component/icon/meoul_icon.dart';
import 'package:meoul/design_system/component/icon/meoul_icons.dart';
import 'package:meoul/design_system/theme/extension/theme_context.dart';
import 'package:meoul/design_system/theme/token/layout_tokens.dart';

class MeoulIconButton extends StatelessWidget {
  const MeoulIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.color,
    this.iconSize = MeoulLayout.iconButtonIconSize,
  }) : assert(iconSize > 0 && iconSize <= MeoulLayout.minTouchTarget);

  final MeoulIcons icon;
  final String label;
  final VoidCallback? onPressed;
  final Color? color;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: MeoulLayout.minTouchTarget,
      child: IconButton(
        tooltip: label,
        onPressed: onPressed,
        padding: EdgeInsets.zero,
        icon: MeoulIcon(
          icon,
          size: iconSize,
          color: onPressed == null ? context.colors.textDisabled : color,
        ),
      ),
    );
  }
}
