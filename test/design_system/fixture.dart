import 'package:flutter/material.dart';
import 'package:meoul/design_system/design_system.dart';

List<MeoulBottomTabItem> bottomTabs({int badgeCount = 0}) => [
  const MeoulBottomTabItem(
    icon: MeoulIcons.home,
    label: '홈',
    minLabelWidth: 14,
    selectedRim: MeoulTabBarRim.outer,
  ),
  MeoulBottomTabItem(
    icon: MeoulIcons.pocket,
    label: '보관함',
    badgeCount: badgeCount,
    minLabelWidth: 41,
  ),
  const MeoulBottomTabItem(
    icon: MeoulIcons.journey,
    label: '여정',
    minLabelWidth: 28,
  ),
  const MeoulBottomTabItem(
    icon: MeoulIcons.settings,
    label: '설정',
    minLabelWidth: 28,
  ),
];

void noop() {}

Widget testApp(Widget child, {double width = 353}) {
  return MaterialApp(
    theme: MeoulTheme.light,
    home: Scaffold(
      body: Center(
        child: SizedBox(width: width, child: child),
      ),
    ),
  );
}
