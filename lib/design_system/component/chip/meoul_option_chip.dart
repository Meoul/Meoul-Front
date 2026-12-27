import 'package:flutter/material.dart';
import 'package:meoul/design_system/component/button/button_glass.dart';
import 'package:meoul/design_system/component/icon/meoul_icon.dart';
import 'package:meoul/design_system/component/icon/meoul_icons.dart';
import 'package:meoul/design_system/theme/extension/theme_context.dart';
import 'package:meoul/design_system/theme/token/layout_tokens.dart';
import 'package:meoul/design_system/theme/token/radius_tokens.dart';
import 'package:meoul/design_system/theme/token/spacing_tokens.dart';
import 'package:meoul/design_system/theme/token/typography_tokens.dart';

/// 현재 값을 표시하고 탭하면 호출자가 옵션 선택 UI를 연다.
class MeoulOptionChip extends StatelessWidget {
  const MeoulOptionChip({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.onPressed,
  }) : _glass = false,
       highlightIcon = false;

  /// 어두운 이미지 위의 꾸미기 옵션. 강조할 아이콘은 호출자가 지정한다.
  const MeoulOptionChip.glass({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.onPressed,
    this.highlightIcon = false,
  }) : _glass = true;

  final MeoulIcons icon;
  final String label;
  final String value;
  final VoidCallback? onPressed;
  final bool highlightIcon;
  final bool _glass;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radius = _glass
        ? ButtonGlass.outlineRadius
        : BorderRadius.circular(MeoulRadius.lg);
    final foreground = _glass ? colors.textInverse : colors.textPrimary;
    final caption = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 1,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: MeoulTypography.captionMedium.copyWith(color: foreground),
        ),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: MeoulTypography.microMedium.copyWith(
            color: _glass ? colors.textInverse : colors.textSecondary,
          ),
        ),
      ],
    );
    final content = InkWell(
      borderRadius: radius,
      onTap: onPressed,
      child: ExcludeSemantics(
        child: Container(
          constraints: const BoxConstraints(
            minHeight: MeoulLayout.optionChipHeight,
          ),
          padding: const EdgeInsets.only(
            left: MeoulSpacing.space12,
            right: MeoulSpacing.space8,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: MeoulSpacing.space8,
            children: [
              MeoulIcon(
                icon,
                size: 20,
                color: highlightIcon ? colors.brandPrimary : foreground,
              ),
              Flexible(
                // 두 줄의 중심은 아이콘 중심보다 1 아래에 있다.
                child: Padding(
                  padding: const EdgeInsets.only(top: MeoulSpacing.space2),
                  child: caption,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: label,
      value: value,
      child: _glass
          ? ButtonGlass(
              tint: colors.glassSurface,
              outlined: true,
              child: Material(type: MaterialType.transparency, child: content),
            )
          : Material(
              color: colors.bgSurface,
              shape: RoundedRectangleBorder(
                borderRadius: radius,
                side: BorderSide(color: colors.borderDefault),
              ),
              child: content,
            ),
    );
  }
}
