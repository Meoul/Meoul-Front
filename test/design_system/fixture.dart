import 'package:flutter/material.dart';
import 'package:meoul/design_system/design_system.dart';

const tabs = [
  MeoulBottomTabItem(icon: MeoulIcons.home, label: '홈'),
  MeoulBottomTabItem(icon: MeoulIcons.pocket, label: '보관함', showBadge: true),
  MeoulBottomTabItem(icon: MeoulIcons.journey, label: '여정'),
  MeoulBottomTabItem(icon: MeoulIcons.settings, label: '설정'),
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
