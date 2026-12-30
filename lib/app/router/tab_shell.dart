import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:meoul/design_system/design_system.dart';

class TabShell extends StatelessWidget {
  const TabShell({super.key, required this.navigationShell});

  static const _homeIndex = 0;
  static const _items = [
    MeoulBottomTabItem(
      icon: MeoulIcons.home,
      label: '홈',
      selectedRim: MeoulTabBarRim.outer,
    ),
    MeoulBottomTabItem(icon: MeoulIcons.pocket, label: '보관함'),
    MeoulBottomTabItem(icon: MeoulIcons.journey, label: '여정'),
    MeoulBottomTabItem(icon: MeoulIcons.settings, label: '설정'),
  ];

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: navigationShell.currentIndex == _homeIndex,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) navigationShell.goBranch(_homeIndex);
      },
      child: Scaffold(
        extendBody: true,
        body: navigationShell,
        bottomNavigationBar: MeoulBottomTabBar(
          items: _items,
          selectedIndex: navigationShell.currentIndex,
          onChanged: _changeTab,
        ),
      ),
    );
  }

  void _changeTab(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }
}
