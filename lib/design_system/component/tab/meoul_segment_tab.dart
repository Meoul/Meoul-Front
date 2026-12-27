import 'package:flutter/material.dart';
import 'package:meoul/design_system/component/tab/tab_count_badge.dart';
import 'package:meoul/design_system/theme/extension/theme_context.dart';
import 'package:meoul/design_system/theme/token/color_tokens.dart';
import 'package:meoul/design_system/theme/token/effect_tokens.dart';
import 'package:meoul/design_system/theme/token/layout_tokens.dart';
import 'package:meoul/design_system/theme/token/spacing_tokens.dart';
import 'package:meoul/design_system/theme/token/typography_tokens.dart';

class MeoulSegmentTab extends StatelessWidget {
  const MeoulSegmentTab({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onChanged,
    this.badgeIndex,
    this.badgeCount = 0,
    this.flat = false,
  }) : assert(badgeCount >= 0),
       assert(badgeCount == 0 || badgeIndex != null);

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final int? badgeIndex;
  final int badgeCount;

  /// E4의 테두리와 선택 그림자가 없는 형태.
  final bool flat;

  @override
  Widget build(BuildContext context) {
    assert(
      labels.length >= 2 && selectedIndex >= 0 && selectedIndex < labels.length,
    );
    assert(
      badgeIndex == null || (badgeIndex! >= 0 && badgeIndex! < labels.length),
    );
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.borderSubtle,
        borderRadius: BorderRadius.circular(flat ? 14 : 10),
        border: flat ? null : Border.all(color: colors.borderDefault),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: MeoulSpacing.space4),
          child: Row(
            children: [
              for (var i = 0; i < labels.length; i++)
                Expanded(child: _tab(context, i)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tab(BuildContext context, int index) {
    final colors = context.colors;
    final selected = selectedIndex == index;
    final hasBadge = badgeIndex == index && badgeCount > 0;
    final radius = BorderRadius.circular(10);
    final style = selected
        ? MeoulTypography.captionMedium
        : MeoulTypography.captionRegular;
    final inactive = flat ? ColorTokens.neutral500 : colors.textSecondary;
    return Semantics(
      button: true,
      selected: selected,
      label: hasBadge ? '${labels[index]}, 새 알림 $badgeCount개' : labels[index],
      child: InkWell(
        borderRadius: radius,
        onTap: () => onChanged(index),
        child: ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Ink(
              decoration: BoxDecoration(
                color: selected ? colors.bgSurface : null,
                borderRadius: radius,
                boxShadow: selected && !flat
                    ? MeoulEffects.selectedSegment
                    : null,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: MeoulLayout.minTouchTarget - 12,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 6,
                  children: [
                    Flexible(
                      child: Text(
                        labels[index],
                        style: style.copyWith(
                          color: selected ? colors.textPrimary : inactive,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (hasBadge) TabCountBadge(count: badgeCount),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
