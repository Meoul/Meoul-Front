import 'package:flutter/material.dart';
import 'package:meoul/design_system/component/button/button_glass.dart';
import 'package:meoul/design_system/component/icon/meoul_icon.dart';
import 'package:meoul/design_system/component/icon/meoul_icons.dart';
import 'package:meoul/design_system/theme/extension/theme_context.dart';
import 'package:meoul/design_system/theme/token/color_tokens.dart';
import 'package:meoul/design_system/theme/token/layout_tokens.dart';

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

  /// 사진이나 어두운 배경 위의 닫기·공유 버튼. 터치 영역은 44로 유지한다.
  const MeoulIconButton.glass({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  }) : _glass = true,
       color = null,
       iconSize = icon == MeoulIcons.close ? 14 : 18,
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
            ? _glassIcon(iconColor)
            : MeoulIcon(icon, size: iconSize, color: iconColor),
      ),
    );
  }

  Widget _glassIcon(Color? iconColor) {
    final glyph = switch (icon) {
      MeoulIcons.close => MeoulIcon(MeoulIcons.glassClose, color: iconColor),
      // 공유 도안은 16×18이고 원의 중심보다 1 위에 놓인다.
      MeoulIcons.share => Padding(
        padding: const EdgeInsets.only(bottom: 2),
        child: SizedBox(
          width: 16,
          child: MeoulIcon(MeoulIcons.glassShare, color: iconColor),
        ),
      ),
      _ => throw ArgumentError.value(icon, 'icon', '닫기와 공유만 지원합니다.'),
    };
    return SizedBox.square(
      dimension: MeoulLayout.glassIconButtonSize,
      child: ButtonGlass(
        tint: ColorTokens.glassClear,
        child: Center(child: glyph),
      ),
    );
  }
}
