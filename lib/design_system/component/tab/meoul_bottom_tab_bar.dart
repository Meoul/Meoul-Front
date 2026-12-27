import 'package:flutter/material.dart';
import 'package:meoul/design_system/component/icon/meoul_icon.dart';
import 'package:meoul/design_system/component/icon/meoul_icons.dart';
import 'package:meoul/design_system/component/surface/glass_surface.dart';
import 'package:meoul/design_system/component/tab/tab_count_badge.dart';
import 'package:meoul/design_system/theme/extension/theme_context.dart';
import 'package:meoul/design_system/theme/token/color_tokens.dart';
import 'package:meoul/design_system/theme/token/layout_tokens.dart';
import 'package:meoul/design_system/theme/token/spacing_tokens.dart';
import 'package:meoul/design_system/theme/token/typography_tokens.dart';

@immutable
class MeoulBottomTabItem {
  const MeoulBottomTabItem({
    required this.icon,
    required this.label,
    this.badgeCount = 0,
  }) : assert(badgeCount >= 0);

  final MeoulIcons icon;
  final String label;
  final int badgeCount;

  // 시안과 앱의 한글 서체가 달라도 선택 시 아이콘의 위치를 유지한다.
  double get _minLabelWidth => switch (icon) {
    MeoulIcons.home => 14,
    MeoulIcons.pocket => 41,
    MeoulIcons.journey || MeoulIcons.settings => 28,
    _ => 0,
  };
}

enum MeoulTabBarVariant {
  glass,

  /// E4와 G1에서 쓰는 테마 배경색 기반의 반투명 탭 바.
  tinted,

  /// B1의 그림자 없는 불투명 탭 바.
  solid,
}

/// 하단 안전 영역과 좌우 여백을 포함한다. 화면 전환은 onChanged에서 처리한다.
class MeoulBottomTabBar extends StatelessWidget {
  const MeoulBottomTabBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onChanged,
    this.variant = MeoulTabBarVariant.glass,
  });

  final List<MeoulBottomTabItem> items;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final MeoulTabBarVariant variant;

  @override
  Widget build(BuildContext context) {
    assert(
      items.length >= 2 && selectedIndex >= 0 && selectedIndex < items.length,
    );
    final colors = context.colors;
    final tint = switch (variant) {
      MeoulTabBarVariant.glass => ColorTokens.glassSurface,
      MeoulTabBarVariant.tinted => colors.bgSurface.withValues(
        alpha: Theme.of(context).brightness == Brightness.dark ? 0.2 : 0.1,
      ),
      MeoulTabBarVariant.solid => colors.bgSurface,
    };

    // 홈은 테두리가 바깥쪽에 있고 나머지 탭은 안쪽 1을 차지한다.
    final outerRim = items[selectedIndex].icon == MeoulIcons.home;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.only(
          left: MeoulLayout.tabBarHorizontalMargin,
          right: MeoulLayout.tabBarHorizontalMargin,
          bottom: MeoulLayout.tabBarSafeAreaGap,
        ),
        child: GlassSurface(
          tint: tint,
          outerRim: outerRim,
          solid: variant == MeoulTabBarVariant.solid,
          child: SizedBox(
            height: MeoulLayout.tabBarHeight,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: MeoulSpacing.space8 + (outerRim ? 0 : 1),
              ),
              child: LayoutBuilder(builder: _buildItems),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildItems(BuildContext context, BoxConstraints constraints) {
    const minWidth = MeoulLayout.minTouchTarget;
    final compact = constraints.maxWidth < 52 * (items.length - 1) + 107;
    final showLabel = constraints.maxWidth >= minWidth * items.length + 40;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (var i = 0; i < items.length; i++)
          if (!showLabel)
            Expanded(child: _tab(context, i, compact: true))
          else if (i == selectedIndex)
            Flexible(child: _tab(context, i, compact: compact, showLabel: true))
          else
            _tab(context, i, compact: compact),
      ],
    );
  }

  Widget _tab(
    BuildContext context,
    int index, {
    required bool compact,
    bool showLabel = false,
  }) {
    final item = items[index];
    final colors = context.colors;
    final selected = selectedIndex == index;
    final foreground = selected ? colors.textInverse : ColorTokens.neutral600;
    final hasBadge = item.badgeCount > 0;
    final icon = MeoulIcon(
      item.icon,
      size: MeoulLayout.iconButtonIconSize,
      color: foreground,
    );
    return Semantics(
      button: true,
      label: hasBadge ? '${item.label}, 새 알림 ${item.badgeCount}개' : item.label,
      selected: selected,
      child: Material(
        color: selected ? colors.tabBarSelected : Colors.transparent,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => onChanged(index),
          child: ExcludeSemantics(
            child: Container(
              height: MeoulLayout.tabBarItemHeight,
              width: showLabel
                  ? null
                  : (compact ? MeoulLayout.minTouchTarget : 52),
              padding: showLabel
                  ? EdgeInsets.symmetric(horizontal: compact ? 10 : 18)
                  : null,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 6,
                children: [
                  if (hasBadge)
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        icon,
                        Positioned(
                          right: -4,
                          top: -3,
                          child: TabCountBadge(
                            count: item.badgeCount,
                            onIcon: true,
                          ),
                        ),
                      ],
                    )
                  else
                    icon,
                  if (showLabel)
                    Flexible(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minWidth: item._minLabelWidth,
                        ),
                        child: Text(
                          item.label,
                          style: MeoulTypography.bodyMedium.copyWith(
                            color: foreground,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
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
