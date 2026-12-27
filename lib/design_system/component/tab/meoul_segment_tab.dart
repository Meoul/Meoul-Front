import 'package:flutter/material.dart';
import 'package:meoul/design_system/theme/extension/theme_context.dart';
import 'package:meoul/design_system/theme/token/color_tokens.dart';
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
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final int? badgeIndex;

  @override
  Widget build(BuildContext context) {
    assert(
      labels.length >= 2 && selectedIndex >= 0 && selectedIndex < labels.length,
    );
    assert(
      badgeIndex == null || (badgeIndex! >= 0 && badgeIndex! < labels.length),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.borderSubtle,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: MeoulSpacing.space4),
        child: Row(
          children: [
            for (var i = 0; i < labels.length; i++)
              Expanded(child: _tab(context, i)),
          ],
        ),
      ),
    );
  }

  Widget _tab(BuildContext context, int index) {
    final colors = context.colors;
    final selected = selectedIndex == index;
    final hasBadge = badgeIndex == index;
    final radius = BorderRadius.circular(10);
    final style = selected
        ? MeoulTypography.captionMedium
        : MeoulTypography.captionRegular;
    return Semantics(
      button: true,
      selected: selected,
      label: hasBadge ? '${labels[index]}, 새 알림' : labels[index],
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: radius,
          onTap: () => onChanged(index),
          child: ExcludeSemantics(
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 6),
              constraints: const BoxConstraints(
                minHeight: MeoulLayout.minTouchTarget - 12,
              ),
              decoration: BoxDecoration(
                color: selected ? colors.bgSurface : null,
                borderRadius: radius,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      labels[index],
                      style: style.copyWith(
                        color: selected
                            ? colors.textPrimary
                            : ColorTokens.neutral500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (hasBadge)
                    Padding(
                      padding: const EdgeInsets.only(left: 3, bottom: 10),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: colors.feedbackDanger,
                        ),
                        child: const SizedBox.square(dimension: 7),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
