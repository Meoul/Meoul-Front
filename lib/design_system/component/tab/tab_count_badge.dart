import 'package:flutter/material.dart';
import 'package:meoul/design_system/theme/extension/theme_context.dart';
import 'package:meoul/design_system/theme/token/layout_tokens.dart';
import 'package:meoul/design_system/theme/token/spacing_tokens.dart';
import 'package:meoul/design_system/theme/token/typography_tokens.dart';

/// 개수가 중복 낭독되지 않도록 상위 탭의 접근성 라벨에만 포함한다.
class TabCountBadge extends StatelessWidget {
  static final _segmentStyle = MeoulTypography.numericChip.copyWith(
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
  );

  const TabCountBadge({super.key, required this.count, this.onIcon = false})
    : assert(count > 0);

  final int count;
  final bool onIcon;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final height = onIcon
        ? MeoulLayout.tabBarBadgeHeight
        : MeoulLayout.segmentBadgeHeight;
    final maxWidth = onIcon
        ? MeoulLayout.tabBarBadgeMaxWidth
        : MeoulLayout.segmentBadgeMaxWidth;
    final style = onIcon ? MeoulTypography.microMedium : _segmentStyle;
    return Container(
      constraints: BoxConstraints(
        minWidth: height,
        maxWidth: count < 10 ? height : maxWidth,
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
                width: MeoulLayout.tabBarBadgeBorderWidth,
                strokeAlign: BorderSide.strokeAlignOutside,
              )
            : null,
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          '$count',
          style: style.copyWith(
            color: colors.textInverse,
            height: height / style.fontSize!,
          ),
        ),
      ),
    );
  }
}
