import 'package:flutter/material.dart';
import 'package:meoul/design_system/component/chip/chip_value.dart';
import 'package:meoul/design_system/component/icon/meoul_icon.dart';
import 'package:meoul/design_system/component/icon/meoul_icons.dart';
import 'package:meoul/design_system/theme/extension/theme_context.dart';
import 'package:meoul/design_system/theme/token/layout_tokens.dart';
import 'package:meoul/design_system/theme/token/radius_tokens.dart';
import 'package:meoul/design_system/theme/token/spacing_tokens.dart';

/// 칩 전체가 충전 버튼이다. 터치 영역을 포함하므로 상단 바의 기본 중앙 정렬을 쓴다.
class MeoulCandyChip extends StatelessWidget {
  const MeoulCandyChip({super.key, required this.count, required this.onCharge})
    : assert(count >= 0);

  final int count;
  final VoidCallback onCharge;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(MeoulRadius.full);
    return Semantics(
      container: true,
      button: true,
      label: '별사탕 충전',
      value: '$count개 보유',
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onCharge,
          borderRadius: radius,
          child: ExcludeSemantics(
            child: SizedBox(
              height: MeoulLayout.minTouchTarget,
              child: Center(widthFactor: 1, child: _chip(context, radius)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _chip(BuildContext context, BorderRadius radius) {
    final colors = context.colors;
    return Ink(
      height: MeoulLayout.candyChipHeight,
      padding: const EdgeInsets.only(
        left: MeoulLayout.candyChipGap,
        right: MeoulSpacing.space4,
      ),
      decoration: BoxDecoration(
        color: colors.candyChipBackground,
        borderRadius: radius,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: MeoulLayout.candyChipGap,
        children: [
          Image.asset(
            'assets/images/meoul_candy_ice.png',
            width: MeoulLayout.candyChipIconSize,
            height: MeoulLayout.candyChipIconSize,
            excludeFromSemantics: true,
          ),
          Flexible(
            child: ChipValue(
              text: '$count',
              color: colors.candyChipForeground,
              minWidth: MeoulLayout.candyChipMinLabelWidth,
            ),
          ),
          Container(
            width: MeoulLayout.candyChipIconSize,
            height: MeoulLayout.candyChipIconSize,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.brandPrimary,
            ),
            child: MeoulIcon(
              MeoulIcons.plus,
              size: MeoulLayout.candyChipPlusSize,
              color: colors.brandOn,
            ),
          ),
        ],
      ),
    );
  }
}
