import 'package:flutter/material.dart';
import 'package:meoul/design_system/component/tab/tab_count_badge.dart';
import 'package:meoul/design_system/theme/extension/theme_context.dart';
import 'package:meoul/design_system/theme/token/effect_tokens.dart';
import 'package:meoul/design_system/theme/token/layout_tokens.dart';
import 'package:meoul/design_system/theme/token/radius_tokens.dart';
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
  }) : _compact = false,
       assert(badgeCount >= 0),
       assert(badgeCount == 0 || badgeIndex != null);

  const MeoulSegmentTab.compact({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onChanged,
  }) : _compact = true,
       flat = false,
       badgeIndex = null,
       badgeCount = 0;

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final int? badgeIndex;
  final int badgeCount;
  final bool _compact;
  final bool flat;

  List<BoxShadow>? get _selectedShadow {
    if (flat) return null;
    return _compact
        ? MeoulEffects.selectedCompactSegment
        : MeoulEffects.selectedSegment;
  }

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
        color: _compact ? colors.compactSegmentBackground : colors.bgControl,
        borderRadius: BorderRadius.circular(
          flat ? MeoulRadius.flatSegment : MeoulRadius.segment,
        ),
        border: flat || _compact
            ? null
            : Border.all(color: colors.borderDefault),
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
    final radius = BorderRadius.circular(MeoulRadius.segment);
    final style = selected
        ? MeoulTypography.captionMedium
        : MeoulTypography.captionRegular;
    final inactive = flat ? colors.contentMuted : colors.textSecondary;
    return Semantics(
      button: true,
      selected: selected,
      label: hasBadge ? '${labels[index]}, 새 알림 $badgeCount개' : labels[index],
      child: InkWell(
        borderRadius: radius,
        onTap: () => onChanged(index),
        child: ExcludeSemantics(
          child: Padding(
            padding: EdgeInsets.symmetric(
              vertical: _compact
                  ? MeoulSpacing.space4
                  : MeoulLayout.segmentVerticalPadding,
            ),
            child: Ink(
              decoration: BoxDecoration(
                color: selected ? colors.bgSurface : null,
                borderRadius: radius,
                boxShadow: selected ? _selectedShadow : null,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: MeoulLayout.segmentItemHeight,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: MeoulLayout.segmentBadgeGap,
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
