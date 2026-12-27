import 'package:flutter/material.dart';
import 'package:meoul/design_system/component/icon/meoul_icon.dart';
import 'package:meoul/design_system/component/icon/meoul_icons.dart';
import 'package:meoul/design_system/component/surface/glass_surface.dart';
import 'package:meoul/design_system/theme/extension/theme_context.dart';
import 'package:meoul/design_system/theme/token/effect_tokens.dart';
import 'package:meoul/design_system/theme/token/layout_tokens.dart';
import 'package:meoul/design_system/theme/token/radius_tokens.dart';
import 'package:meoul/design_system/theme/token/spacing_tokens.dart';
import 'package:meoul/design_system/theme/token/typography_tokens.dart';

@immutable
class MeoulBottomTabItem {
  const MeoulBottomTabItem({
    required this.icon,
    required this.label,
    this.showBadge = false,
  });

  final MeoulIcons icon;
  final String label;
  final bool showBadge;
}

/// 하단 안전 영역과 좌우 여백을 포함한다. 화면 전환은 onChanged에서 처리한다.
class MeoulBottomTabBar extends StatelessWidget {
  const MeoulBottomTabBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onChanged,
  });

  final List<MeoulBottomTabItem> items;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    assert(
      items.length >= 2 && selectedIndex >= 0 && selectedIndex < items.length,
    );
    final radius = BorderRadius.circular(MeoulRadius.xxl);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.only(
          left: MeoulLayout.tabBarHorizontalMargin,
          right: MeoulLayout.tabBarHorizontalMargin,
          bottom: MeoulLayout.tabBarSafeAreaGap,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: MeoulEffects.floatingTabBar,
          ),
          child: GlassSurface(
            borderRadius: radius,
            child: SizedBox(
              height: MeoulLayout.tabBarHeight,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: MeoulSpacing.space8 + 1,
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final compact =
                        constraints.maxWidth < 52 * (items.length - 1) + 104;
                    final showLabel =
                        constraints.maxWidth >=
                        MeoulLayout.minTouchTarget * items.length + 40;
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        for (var i = 0; i < items.length; i++)
                          if (i == selectedIndex && showLabel)
                            Flexible(
                              child: _tab(context, i, compact, showLabel: true),
                            )
                          else
                            _tab(context, i, compact),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _tab(
    BuildContext context,
    int index,
    bool compact, {
    bool showLabel = false,
  }) {
    final item = items[index];
    final colors = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final foreground = dark ? colors.brandOn : colors.brandBlack;
    final selected = selectedIndex == index;

    return Semantics(
      button: true,
      label: item.showBadge ? '${item.label}, 새 알림' : item.label,
      selected: selected,
      child: Material(
        color: selected
            ? colors.glassActive.withValues(alpha: dark ? 0.14 : 0.07)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => onChanged(index),
          child: ExcludeSemantics(
            child: Container(
              height: MeoulLayout.tabBarItemHeight,
              padding: EdgeInsets.symmetric(
                horizontal: compact
                    ? 10
                    : showLabel
                    ? 18
                    : 14,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      MeoulIcon(
                        item.icon,
                        size: MeoulLayout.iconButtonIconSize,
                        color: foreground,
                      ),
                      if (item.showBadge)
                        Positioned(
                          right: -2,
                          bottom: -2,
                          child: Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: colors.feedbackDanger,
                              border: Border.all(
                                color: colors.glassTint,
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (showLabel)
                    Flexible(
                      child: Text(
                        item.label,
                        style: MeoulTypography.captionMedium.copyWith(
                          color: foreground,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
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
