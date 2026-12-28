import 'package:flutter/material.dart';
import 'package:meoul/design_system/design_system.dart';

import '../fixture.dart';
import 'golden_helper.dart';

const tabSample = GoldenSample('tabs', _tabs);

Widget _tabs() {
  final tabs = bottomTabs();
  return Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      sampleColumn([
        MeoulSegmentTab.compact(
          labels: const ['노래 0', '쪽지 0'],
          selectedIndex: 0,
          onChanged: (_) {},
        ),
        for (final (index, flat) in [(0, false), (1, false), (1, true)])
          MeoulSegmentTab(
            labels: const ['노래 4', '쪽지 24'],
            selectedIndex: index,
            badgeIndex: 1,
            badgeCount: 1,
            flat: flat,
            onChanged: (_) {},
          ),
      ]),
      for (var index = 0; index < tabs.length; index++)
        MeoulBottomTabBar(items: tabs, selectedIndex: index, onChanged: (_) {}),
      for (final index in [1, 3])
        MeoulBottomTabBar(
          items: bottomTabs(badgeCount: 1),
          selectedIndex: index,
          variant: MeoulTabBarVariant.tinted,
          onChanged: (_) {},
        ),
      MeoulBottomTabBar(
        items: tabs,
        selectedIndex: 0,
        variant: MeoulTabBarVariant.solid,
        onChanged: (_) {},
      ),
    ],
  );
}
