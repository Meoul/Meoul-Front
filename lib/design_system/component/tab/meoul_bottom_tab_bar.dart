import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:meoul/design_system/component/icon/meoul_icon.dart';
import 'package:meoul/design_system/component/icon/meoul_icons.dart';
import 'package:meoul/design_system/component/surface/glass_surface.dart';
import 'package:meoul/design_system/component/tab/tab_count_badge.dart';
import 'package:meoul/design_system/theme/extension/theme_context.dart';
import 'package:meoul/design_system/theme/token/layout_tokens.dart';
import 'package:meoul/design_system/theme/token/spacing_tokens.dart';
import 'package:meoul/design_system/theme/token/typography_tokens.dart';

enum MeoulTabBarRim { inner, outer }

@immutable
class MeoulBottomTabItem {
  const MeoulBottomTabItem({
    required this.icon,
    required this.label,
    this.badgeCount = 0,
    this.minLabelWidth = 0,
    this.selectedRim = MeoulTabBarRim.inner,
  }) : assert(badgeCount >= 0),
       assert(minLabelWidth >= 0 && minLabelWidth < double.infinity);

  final MeoulIcons icon;
  final String label;
  final int badgeCount;
  final double minLabelWidth;

  /// 이 항목이 선택됐을 때 탭 바 전체에 적용할 테두리.
  final MeoulTabBarRim selectedRim;

  bool get _hasBadge => badgeCount > 0;
}

enum MeoulTabBarVariant { glass, tinted, solid }

class MeoulBottomTabBar extends StatelessWidget {
  static const _lightTintOpacity = 0.1;
  static const _darkTintOpacity = 0.2;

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
      MeoulTabBarVariant.glass => colors.glassSurface,
      MeoulTabBarVariant.tinted => colors.bgSurface.withValues(
        alpha: Theme.of(context).brightness == Brightness.dark
            ? _darkTintOpacity
            : _lightTintOpacity,
      ),
      MeoulTabBarVariant.solid => colors.bgSurface,
    };

    final outerRim = items[selectedIndex].selectedRim == MeoulTabBarRim.outer;
    final rimInset = outerRim
        ? MeoulSpacing.space0
        : MeoulLayout.glassBorderWidth;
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
                horizontal: MeoulSpacing.space8 + rimInset,
              ),
              child: LayoutBuilder(builder: _buildItems),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildItems(BuildContext context, BoxConstraints constraints) {
    const selectedInsets =
        MeoulLayout.tabBarSelectedPadding * 2 +
        MeoulLayout.iconButtonIconSize +
        MeoulLayout.tabBarLabelGap;
    final labelRoom =
        constraints.maxWidth -
        MeoulLayout.tabBarIconItemWidth * (items.length - 1) -
        selectedInsets;
    final compact =
        labelRoom <
        math.max(MeoulSpacing.space40, items[selectedIndex].minLabelWidth);
    final showLabel =
        constraints.maxWidth >=
        MeoulLayout.minTouchTarget * items.length + MeoulSpacing.space40;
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
    final foreground = selected ? colors.textInverse : colors.tabBarInactive;
    final iconWidth = compact
        ? MeoulLayout.minTouchTarget
        : MeoulLayout.tabBarIconItemWidth;
    const compactPadding =
        (MeoulLayout.minTouchTarget - MeoulLayout.iconButtonIconSize) / 2;
    final labelPadding = compact
        ? compactPadding
        : MeoulLayout.tabBarSelectedPadding;
    final content = Container(
      height: MeoulLayout.tabBarItemHeight,
      width: showLabel ? null : iconWidth,
      padding: showLabel
          ? EdgeInsets.symmetric(horizontal: labelPadding)
          : null,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: MeoulLayout.tabBarLabelGap,
        children: [
          _TabIcon(item: item, color: foreground),
          if (showLabel)
            Flexible(
              child: _TabLabel(item: item, color: foreground),
            ),
        ],
      ),
    );
    return Semantics(
      button: true,
      label: item._hasBadge
          ? '${item.label}, 새 알림 ${item.badgeCount}개'
          : item.label,
      selected: selected,
      child: Material(
        color: selected ? colors.tabBarSelected : Colors.transparent,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => onChanged(index),
          child: ExcludeSemantics(child: content),
        ),
      ),
    );
  }
}

class _TabIcon extends StatelessWidget {
  const _TabIcon({required this.item, required this.color});

  final MeoulBottomTabItem item;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final icon = MeoulIcon(
      item.icon,
      size: MeoulLayout.iconButtonIconSize,
      color: color,
    );
    if (!item._hasBadge) return icon;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        icon,
        Positioned(
          right: MeoulLayout.tabBarBadgeRight,
          top: MeoulLayout.tabBarBadgeTop,
          child: TabCountBadge(count: item.badgeCount, onIcon: true),
        ),
      ],
    );
  }
}

class _TabLabel extends StatelessWidget {
  const _TabLabel({required this.item, required this.color});

  final MeoulBottomTabItem item;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(minWidth: item.minLabelWidth),
      child: Text(
        item.label,
        style: MeoulTypography.bodyMedium.copyWith(color: color),
        textAlign: TextAlign.center,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
