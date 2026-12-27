import 'package:flutter/material.dart';
import 'package:meoul/design_system/component/icon/meoul_icon.dart';
import 'package:meoul/design_system/component/icon/meoul_icons.dart';
import 'package:meoul/design_system/theme/extension/theme_context.dart';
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
  const RadioIndicator({super.key, required this.selected, this.flat = false});

  final bool selected;

  /// 그림자 없이 24 크기로 표시하는 형태.
  final bool flat;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final size = flat ? 24.0 : 22.0;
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
                width: flat ? 1.6 : 1.5,
              ),
        boxShadow: selected && !flat
            ? [
                BoxShadow(
                  color: colors.brandPrimary.withValues(alpha: 0.22),
                  spreadRadius: 3,
                ),
              ]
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
