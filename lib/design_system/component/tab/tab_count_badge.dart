import 'package:flutter/material.dart';
import 'package:meoul/design_system/theme/extension/theme_context.dart';
import 'package:meoul/design_system/theme/token/spacing_tokens.dart';
import 'package:meoul/design_system/theme/token/typography_tokens.dart';

/// 개수가 중복 낭독되지 않도록 상위 탭의 접근성 라벨에만 포함한다.
class TabCountBadge extends StatelessWidget {
  const TabCountBadge({super.key, required this.count, this.onIcon = false})
    : assert(count > 0);

  final int count;
  final bool onIcon;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final height = onIcon ? 14.0 : 16.0;
    final style = onIcon
        ? MeoulTypography.microMedium.copyWith(height: 14 / 11)
        : MeoulTypography.numericChip.copyWith(
            fontWeight: FontWeight.w700,
            height: 16 / 10,
            letterSpacing: 0,
          );
    return Container(
      constraints: BoxConstraints(
        minWidth: height,
        maxWidth: count < 10 ? height : (onIcon ? 32 : 48),
      ),
      height: height,
      padding: EdgeInsets.symmetric(
        horizontal: onIcon ? MeoulSpacing.space2 : MeoulSpacing.space4,
      ),
      decoration: BoxDecoration(
        color: colors.feedbackDanger,
        borderRadius: BorderRadius.circular(height / 2),
        border: onIcon
            ? Border.all(
                color: colors.textInverse,
                width: 1.5,
                strokeAlign: BorderSide.strokeAlignOutside,
              )
            : null,
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text('$count', style: style.copyWith(color: colors.textInverse)),
      ),
    );
  }
}
