import 'package:flutter/material.dart';
import 'package:meoul/design_system/component/icon/meoul_icon.dart';
import 'package:meoul/design_system/component/icon/meoul_icons.dart';
import 'package:meoul/design_system/theme/extension/theme_context.dart';
import 'package:meoul/design_system/theme/token/color_tokens.dart';
import 'package:meoul/design_system/theme/token/layout_tokens.dart';

class MeoulRadio extends StatelessWidget {
  const MeoulRadio({
    super.key,
    required this.selected,
    required this.label,
    required this.onPressed,
  });

  final bool selected;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      checked: selected,
      inMutuallyExclusiveGroup: true,
      enabled: onPressed != null,
      child: InkResponse(
        onTap: onPressed,
        radius: MeoulLayout.minTouchTarget / 2,
        child: SizedBox.square(
          dimension: MeoulLayout.minTouchTarget,
          child: Center(child: RadioIndicator(selected: selected)),
        ),
      ),
    );
  }
}

/// 행 전체가 선택 영역인 경우에는 표시만 재사용한다.
class RadioIndicator extends StatelessWidget {
  const RadioIndicator({super.key, required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      width: 22,
      height: 22,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? colors.brandPrimary : null,
        border: selected
            ? null
            : Border.all(color: ColorTokens.neutral300, width: 1.5),
        boxShadow: selected
            ? [
                BoxShadow(
                  color: colors.brandPrimary.withValues(alpha: 0.22),
                  spreadRadius: 3,
                ),
              ]
            : null,
      ),
      child: selected
          ? MeoulIcon(MeoulIcons.radioCheck, color: colors.brandOn)
          : null,
    );
  }
}
