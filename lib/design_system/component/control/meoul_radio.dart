import 'package:flutter/material.dart';
import 'package:meoul/design_system/component/icon/meoul_icon.dart';
import 'package:meoul/design_system/component/icon/meoul_icons.dart';
import 'package:meoul/design_system/theme/extension/theme_context.dart';
import 'package:meoul/design_system/theme/token/effect_tokens.dart';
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

/// 행 전체가 터치를 처리할 때 선택 영역이 겹치지 않도록 표시만 분리한다.
class RadioIndicator extends StatelessWidget {
  const RadioIndicator({super.key, required this.selected, this.flat = false});

  final bool selected;
  final bool flat;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final size = flat ? MeoulLayout.flatRadioSize : MeoulLayout.radioSize;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? colors.brandPrimary : null,
        border: selected
            ? null
            : Border.all(
                color: flat ? colors.borderStrong : colors.radioBorder,
                width: flat
                    ? MeoulLayout.flatRadioBorderWidth
                    : MeoulLayout.radioBorderWidth,
              ),
        boxShadow: selected && !flat
            ? MeoulEffects.selectedRadio(colors.brandPrimary)
            : null,
      ),
      child: selected
          ? MeoulIcon(
              flat ? MeoulIcons.compactRadioCheck : MeoulIcons.radioCheck,
              color: flat ? colors.textInverse : colors.brandOn,
            )
          : null,
    );
  }
}
