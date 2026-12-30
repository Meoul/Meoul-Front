import 'package:flutter/material.dart';
import 'package:meoul/design_system/component/icon/meoul_icon.dart';
import 'package:meoul/design_system/component/icon/meoul_icons.dart';
import 'package:meoul/design_system/component/surface/glass_panel.dart';
import 'package:meoul/design_system/theme/extension/theme_context.dart';
import 'package:meoul/design_system/theme/token/layout_tokens.dart';
import 'package:meoul/design_system/theme/token/spacing_tokens.dart';

class MeoulIconButton extends StatelessWidget {
  const MeoulIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.color,
    this.iconSize = MeoulLayout.iconButtonIconSize,
  }) : _glass = false,
       assert(iconSize > 0 && iconSize <= MeoulLayout.minTouchTarget);

  const MeoulIconButton.glass({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  }) : _glass = true,
       color = null,
       iconSize = icon == MeoulIcons.close
           ? MeoulLayout.glassCloseIconSize
           : MeoulLayout.glassShareIconSize,
       assert(icon == MeoulIcons.close || icon == MeoulIcons.share);

  final MeoulIcons icon;
  final String label;
  final VoidCallback? onPressed;
  final Color? color;
  final double iconSize;
  final bool _glass;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final foreground = _glass ? colors.textInverse : color;
    final iconColor = onPressed == null ? colors.textDisabled : foreground;
    return SizedBox.square(
      dimension: MeoulLayout.minTouchTarget,
      child: IconButton(
        tooltip: label,
        onPressed: onPressed,
        padding: EdgeInsets.zero,
        iconSize: _glass ? MeoulLayout.glassIconButtonSize : iconSize,
        icon: _glass
            ? _glassIcon(iconColor, colors.glassClear)
            : MeoulIcon(icon, size: iconSize, color: iconColor),
      ),
    );
  }

  Widget _glassIcon(Color? iconColor, Color tint) {
    final glyph = switch (icon) {
      MeoulIcons.close => MeoulIcon(MeoulIcons.glassClose, color: iconColor),
      // 중앙 정렬에서 아이콘을 1px 올리려면 아래 여백이 2px 필요하다.
      MeoulIcons.share => Padding(
        padding: const EdgeInsets.only(bottom: MeoulSpacing.space2),
        child: SizedBox(
          width: MeoulLayout.glassShareIconWidth,
          child: MeoulIcon(MeoulIcons.glassShare, color: iconColor),
        ),
      ),
      _ => throw ArgumentError.value(icon, 'icon', '닫기와 공유만 지원합니다.'),
    };
    return SizedBox.square(
      dimension: MeoulLayout.glassIconButtonSize,
      child: GlassPanel(
        tint: tint,
        child: Center(child: glyph),
      ),
    );
  }
}
