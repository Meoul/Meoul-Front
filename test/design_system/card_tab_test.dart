import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/design_system/design_system.dart';

import 'fixture.dart';

void main() {
  testWidgets('곡 행은 순위와 보관함을 구분하고 전체를 한 번의 선택으로 처리한다', (tester) async {
    var taps = 0;
    for (final selected in [false, true]) {
      await tester.pumpWidget(
        testApp(
          MeoulTrackRow(
            title: 'seasons',
            artist: 'wave to earth',
            cover: const Placeholder(),
            selected: selected,
            rank: selected ? null : 1,
            onTap: () => taps++,
          ),
          width: 393,
        ),
      );
      final row = find.byType(MeoulTrackRow);
      expect(tester.getSize(row), const Size(393, 76));
      expect(tester.getSize(find.byType(Placeholder)), const Size.square(52));
      expect(find.text('1'), selected ? findsNothing : findsOneWidget);
      expect(
        tester.getSemantics(row),
        isSemantics(isChecked: selected, hasTapAction: true),
      );
      await tester.tapAt(tester.getCenter(row) + const Offset(170, 0));
      await tester.pumpAndSettle();
    }
    expect(taps, 2);
  });

  testWidgets('배지, 날짜와 긴 장소명을 좁은 폭에 표시한다', (tester) async {
    await tester.pumpWidget(
      testApp(
        const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            MeoulBadge(),
            MeoulDatePlace(
              date: '2026. 9. 29',
              place: '뚝섬한강공원 수변무대 앞 벤치가 있는 곳',
            ),
          ],
        ),
        width: 240,
      ),
    );
    expect(tester.getSize(find.byType(MeoulBadge)).height, 18);
    final metadata = find.byType(MeoulDatePlace);
    expect(tester.getSize(metadata).height, 16);
    final text = tester.widget<Text>(
      find.text('2026. 9. 29 · 뚝섬한강공원 수변무대 앞 벤치가 있는 곳'),
    );
    expect(text.maxLines, 1);
    expect(text.overflow, TextOverflow.ellipsis);
    expect(text.style?.fontSize, 11);
    expect(text.style?.fontWeight, FontWeight.w500);
    expect(text.style?.color, const Color(0xFF_8C8C8C));
    expect(
      find.descendant(of: metadata, matching: find.byType(DecoratedBox)),
      findsNothing,
    );
    expect(find.text('NEW'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('다크 모드의 날짜와 장소는 흰색 한 줄로 표시한다', (tester) async {
    await tester.pumpWidget(
      testApp(
        Theme(
          data: MeoulTheme.dark,
          child: const MeoulDatePlace(date: '오늘', place: '성수역 3번 출구'),
        ),
      ),
    );
    final text = tester.widget<Text>(find.text('오늘 · 성수역 3번 출구'));
    expect(text.style?.color, Colors.white);
    expect(text.maxLines, 1);
  });

  testWidgets('빈 상태 탭은 높이 40에 테두리 없이 선택 영역 32와 그림자를 표시한다', (tester) async {
    final changes = <int>[];
    await tester.pumpWidget(
      testApp(
        MeoulSegmentTab.compact(
          labels: const ['노래 0', '쪽지 0'],
          selectedIndex: 0,
          onChanged: changes.add,
        ),
      ),
    );
    final tab = find.byType(MeoulSegmentTab);
    expect(tester.getSize(tab), const Size(353, 40));
    final boxes = find.descendant(of: tab, matching: find.byType(DecoratedBox));
    final outer = tester.widget<DecoratedBox>(boxes.first);
    final background = outer.decoration as BoxDecoration;
    expect(background.color, const Color(0xFF_FAFAFA));
    expect(background.border, isNull);
    final items = find.descendant(of: tab, matching: find.byType(Ink));
    expect(tester.getSize(items.first), const Size(172.5, 32));
    expect(
      tester.getTopLeft(items.first) - tester.getTopLeft(tab),
      const Offset(4, 4),
    );
    final selected =
        tester.widget<Ink>(items.first).decoration as BoxDecoration;
    final inactive = tester.widget<Ink>(items.last).decoration as BoxDecoration;
    expect(selected.color, Colors.white);
    expect(selected.boxShadow?.single.blurRadius, 6);
    expect(selected.boxShadow?.single.offset, const Offset(0, 2));
    expect(selected.boxShadow?.single.color, const Color(0x0F_0E0C13));
    expect(inactive.boxShadow, isNull);
    await tester.tap(find.text('쪽지 0'));
    expect(changes, [1]);
  });

  testWidgets('세그먼트는 선택값과 알림을 구분하고 누른 탭의 인덱스를 전달한다', (tester) async {
    final changes = <int>[];
    await tester.pumpWidget(
      testApp(
        MeoulSegmentTab(
          labels: const ['노래 4', '쪽지 24'],
          selectedIndex: 0,
          badgeIndex: 1,
          badgeCount: 1,
          onChanged: changes.add,
        ),
      ),
    );
    final tab = find.byType(MeoulSegmentTab);
    expect(tester.getSize(tab), const Size(353, 44));
    final items = find.descendant(of: tab, matching: find.byType(Ink));
    final selected =
        tester.widget<Ink>(items.first).decoration as BoxDecoration;
    expect(selected.boxShadow?.single.blurRadius, 8);
    final note = find.bySemanticsLabel('쪽지 24, 새 알림 1개');
    expect(
      tester.getSemantics(note),
      isSemantics(isSelected: false, hasTapAction: true),
    );
    await tester.tap(find.text('쪽지 24'));
    await tester.pumpAndSettle();
    expect(changes, [1]);
    expect(
      tester.getSemantics(find.bySemanticsLabel('노래 4')),
      isSemantics(isSelected: true),
    );
  });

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

  testWidgets('양쪽 탭에서 부모가 알림 수를 갱신하고 0이면 배지를 숨긴다', (tester) async {
    for (final count in [12, 0]) {
      await tester.pumpWidget(
        testApp(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              MeoulSegmentTab(
                labels: const ['노래 4', '쪽지 24'],
                selectedIndex: 1,
                flat: true,
                badgeIndex: 1,
                badgeCount: count,
                onChanged: (_) {},
              ),
              MeoulBottomTabBar(
                items: bottomTabs(badgeCount: count),
                selectedIndex: 0,
                variant: MeoulTabBarVariant.solid,
                onChanged: (_) {},
              ),
            ],
          ),
          width: 320,
        ),
      );
      final suffix = count == 0 ? '' : ', 새 알림 12개';
      final tab = find.byType(MeoulSegmentTab);
      expect(tester.getSize(tab), const Size(320, 44));
      final items = find.descendant(of: tab, matching: find.byType(Ink));
      final selected =
          tester.widget<Ink>(items.last).decoration as BoxDecoration;
      expect(selected.boxShadow, isNull);
      expect(find.bySemanticsLabel('보관함$suffix'), findsOneWidget);
      expect(find.bySemanticsLabel('쪽지 24$suffix'), findsOneWidget);
      expect(find.text('12'), count == 0 ? findsNothing : findsNWidgets(2));
      expect(find.text('0'), findsNothing);
      expect(tester.takeException(), isNull);
    }
  });
}
