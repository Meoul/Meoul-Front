import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/design_system/design_system.dart';

import '../../fixture.dart';

void main() {
  testWidgets('하단 탭은 안전 영역을 한 번만 적용하고 비활성 탭도 이름으로 선택할 수 있다', (tester) async {
    final changes = <int>[];
    for (final (width, bottom) in [
      (393.0, 34.0),
      (320.0, 0.0),
      (270.0, 24.0),
    ]) {
      await tester.pumpWidget(
        testApp(
          MediaQuery(
            data: MediaQueryData(padding: EdgeInsets.only(bottom: bottom)),
            child: MeoulBottomTabBar(
              items: bottomTabs(badgeCount: 1),
              selectedIndex: 1,
              onChanged: changes.add,
            ),
          ),
          width: width,
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byType(MeoulBottomTabBar)),
        Size(width, 64 + 8 + bottom),
      );
      expect(tester.getSize(find.byType(BackdropFilter)), Size(width - 40, 64));
      expect(find.byType(MeoulIcon), findsNWidgets(4));
      expect(find.text('보관함'), width == 270 ? findsNothing : findsOneWidget);
      expect(find.text('설정'), findsNothing);
      expect(
        tester.getSemantics(find.bySemanticsLabel('보관함, 새 알림 1개')),
        isSemantics(isSelected: true),
      );
      await tester.tap(find.bySemanticsLabel('설정'));
      await tester.pumpAndSettle();
    }
    expect(changes, [3, 3, 3]);
  });

  testWidgets('하단 탭은 선택한 항목에만 라벨과 배경을 표시한다', (tester) async {
    final items = bottomTabs();
    for (var selected = 0; selected < items.length; selected++) {
      await tester.pumpWidget(
        testApp(
          MeoulBottomTabBar(
            items: items,
            selectedIndex: selected,
            onChanged: (_) {},
          ),
          width: 393,
        ),
      );
      await tester.pumpAndSettle();
      final bar = find.byType(MeoulBottomTabBar);
      final surfaces = find.descendant(
        of: bar,
        matching: find.byType(Material),
      );
      expect(surfaces, findsNWidgets(items.length));
      for (var i = 0; i < items.length; i++) {
        final active = i == selected;
        final surface = surfaces.at(i);
        final icon = find.byType(MeoulIcon).at(i);
        expect(tester.getSize(surface).height, 48);
        expect(tester.getSize(icon), const Size.square(24));
        expect(tester.widget<MeoulIcon>(icon).icon, items[i].icon);
        expect(
          tester.widget<MeoulIcon>(icon).color,
          active ? Colors.white : const Color(0xFF_6B6B6B),
        );
        expect(
          tester.widget<Material>(surface).color,
          active ? const Color(0xB8_14141A) : Colors.transparent,
        );
        expect(
          find.text(items[i].label),
          active ? findsOneWidget : findsNothing,
        );
        expect(
          tester.getTopLeft(icon) - tester.getTopLeft(surface),
          Offset(active ? 18 : 14, 12),
        );
      }
    }
  });

  testWidgets('아이콘과 순서에 관계없이 항목별 라벨 너비와 바 테두리를 적용한다', (tester) async {
    const items = [
      MeoulBottomTabItem(icon: MeoulIcons.home, label: '탭'),
      MeoulBottomTabItem(
        icon: MeoulIcons.bell,
        label: '알림',
        minLabelWidth: 60,
        selectedRim: MeoulTabBarRim.outer,
      ),
      MeoulBottomTabItem(icon: MeoulIcons.pocket, label: '탭'),
    ];
    final widths = <double>[];
    for (var selected = 0; selected < items.length; selected++) {
      await tester.pumpWidget(
        testApp(
          MeoulBottomTabBar(
            items: items,
            selectedIndex: selected,
            onChanged: (_) {},
          ),
          width: 393,
        ),
      );
      final surface = tester.getRect(find.byType(BackdropFilter));
      final tabs = find.descendant(
        of: find.byType(MeoulBottomTabBar),
        matching: find.byType(Material),
      );
      final first = tester.getRect(tabs.first);
      expect(first.left - surface.left, selected == 1 ? 8 : 9);
      widths.add(tester.getSize(find.text(items[selected].label)).width);
    }
    expect(widths[0], lessThan(41));
    expect(widths[1], 60);
    expect(widths[2], widths[0]);
  });

  testWidgets('좁은 폭에서는 긴 라벨의 최소 폭보다 다른 탭의 터치 영역을 우선한다', (tester) async {
    const label = '최근에 재생한 아주 긴 노래 목록';
    final changes = <int>[];
    await tester.pumpWidget(
      testApp(
        MeoulBottomTabBar(
          items: const [
            MeoulBottomTabItem(icon: MeoulIcons.bell, label: '알림'),
            MeoulBottomTabItem(
              icon: MeoulIcons.music,
              label: label,
              minLabelWidth: 200,
            ),
            MeoulBottomTabItem(icon: MeoulIcons.pin, label: '지도'),
          ],
          selectedIndex: 1,
          onChanged: changes.add,
        ),
        width: 270,
      ),
    );
    expect(tester.getSize(find.text(label)).width, lessThan(200));
    for (final name in ['알림', label, '지도']) {
      final tab = find.bySemanticsLabel(name);
      expect(tester.getSize(tab).width, greaterThanOrEqualTo(44));
      await tester.tap(tab);
    }
    expect(changes, [0, 1, 2]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('선택과 무관하게 보관함 알림 수를 아이콘 우측 상단에 한 번만 읽어 준다', (tester) async {
    for (final selected in [1, 3]) {
      await tester.pumpWidget(
        testApp(
          MeoulBottomTabBar(
            items: bottomTabs(badgeCount: 1),
            selectedIndex: selected,
            variant: MeoulTabBarVariant.tinted,
            onChanged: (_) {},
          ),
          width: 393,
        ),
      );
      final pocket = find.byType(MeoulIcon).at(1);
      expect(
        tester.getCenter(find.text('1')) - tester.getTopLeft(pocket),
        const Offset(21, 4),
      );
      expect(find.bySemanticsLabel('보관함, 새 알림 1개'), findsOneWidget);
      expect(find.bySemanticsLabel('1'), findsNothing);
    }
  });
}
