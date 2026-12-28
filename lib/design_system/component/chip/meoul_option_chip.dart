import 'package:flutter/material.dart';
import 'package:meoul/design_system/component/icon/meoul_icon.dart';
import 'package:meoul/design_system/component/icon/meoul_icons.dart';
import 'package:meoul/design_system/component/surface/glass_panel.dart';
import 'package:meoul/design_system/theme/extension/theme_context.dart';
import 'package:meoul/design_system/theme/token/layout_tokens.dart';
import 'package:meoul/design_system/theme/token/radius_tokens.dart';
import 'package:meoul/design_system/theme/token/spacing_tokens.dart';
import 'package:meoul/design_system/theme/token/typography_tokens.dart';

class MeoulOptionChip extends StatelessWidget {
  const MeoulOptionChip({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.onPressed,
  }) : _glass = false,
       highlightIcon = false;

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
        ? GlassPanel.outlineRadius
        : BorderRadius.circular(MeoulRadius.lg);
    final content = InkWell(
      borderRadius: radius,
      onTap: onPressed,
      child: ExcludeSemantics(child: _content(context)),
    );

    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: label,
      value: value,
      child: _glass
          ? GlassPanel(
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

  Widget _content(BuildContext context) {
    final colors = context.colors;
    final foreground = _glass ? colors.textInverse : colors.textPrimary;
    return Container(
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
            size: MeoulLayout.optionChipIconSize,
            color: highlightIcon ? colors.brandPrimary : foreground,
          ),
          Flexible(
            child: _OptionCaption(
              label: label,
              value: value,
              labelColor: foreground,
              valueColor: _glass ? colors.textInverse : colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _OptionCaption extends StatelessWidget {
  const _OptionCaption({
    required this.label,
    required this.value,
    required this.labelColor,
    required this.valueColor,
  });

  final String label;
  final String value;
  final Color labelColor;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      // 시안에 맞춰 두 줄 텍스트의 중심을 아이콘보다 1px 낮춘다.
      padding: const EdgeInsets.only(top: MeoulSpacing.space2),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: MeoulLayout.optionChipTextGap,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: MeoulTypography.captionMedium.copyWith(color: labelColor),
          ),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: MeoulTypography.microMedium.copyWith(color: valueColor),
          ),
        ],
      ),
    );
  }
}
