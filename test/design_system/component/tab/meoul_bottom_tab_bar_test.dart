import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/design_system/design_system.dart';

import '../../fixture.dart';

void main() {
  group('MeoulBottomTabBar', () {
    for (final (width, bottom) in const [
      (393.0, 34.0),
      (320.0, 0.0),
      (270.0, 24.0),
    ]) {
      testWidgets(
        '너비 ${width.toInt()} / 하단 여백 ${bottom.toInt()} / 안전 영역을 한 번만 적용한다',
        (tester) async {
          final changes = <int>[];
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
          expect(
            tester.getSize(find.byType(BackdropFilter)),
            Size(width - 40, 64),
          );
          expect(find.byType(MeoulIcon), findsNWidgets(4));
          expect(
            find.text('보관함'),
            width == 270 ? findsNothing : findsOneWidget,
          );
          expect(find.text('설정'), findsNothing);
          expect(
            tester.getSemantics(find.bySemanticsLabel('보관함, 새 알림 1개')),
            isSemantics(isSelected: true),
          );
          await tester.tap(find.bySemanticsLabel('설정'));
          await tester.pumpAndSettle();
          expect(changes, [3]);
        },
      );
    }

    final items = bottomTabs();
    for (var selected = 0; selected < items.length; selected++) {
      testWidgets('${items[selected].label} 선택 시 해당 탭만 라벨과 배경을 표시한다', (
        tester,
      ) async {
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
      });
    }

    group('항목별 최소 너비와 테두리', () {
      const tabs = [
        MeoulBottomTabItem(icon: MeoulIcons.home, label: '탭'),
        MeoulBottomTabItem(
          icon: MeoulIcons.bell,
          label: '알림',
          minLabelWidth: 60,
          selectedRim: MeoulTabBarRim.outer,
        ),
        MeoulBottomTabItem(icon: MeoulIcons.pocket, label: '탭'),
      ];
      Future<double> labelWidth(WidgetTester tester, int selected) async {
        await tester.pumpWidget(
          testApp(
            MeoulBottomTabBar(
              items: tabs,
              selectedIndex: selected,
              onChanged: (_) {},
            ),
            width: 393,
          ),
        );
        final surface = tester.getRect(find.byType(BackdropFilter));
        final surfaces = find.descendant(
          of: find.byType(MeoulBottomTabBar),
          matching: find.byType(Material),
        );
        final first = tester.getRect(surfaces.first);
        expect(first.left - surface.left, selected == 1 ? 8 : 9);
        return tester.getSize(find.text(tabs[selected].label)).width;
      }

      testWidgets('알림 탭에 지정한 최소 너비를 적용한다', (tester) async {
        expect(await labelWidth(tester, 1), 60);
      });

      testWidgets('같은 라벨은 아이콘과 순서가 달라도 너비가 같다', (tester) async {
        final first = await labelWidth(tester, 0);
        final last = await labelWidth(tester, 2);
        expect(first, lessThan(41));
        expect(last, first);
      });
    });

    group('좁은 화면에서 긴 라벨과 터치 영역', () {
      const label = '최근에 재생한 아주 긴 노래 목록';
      const tabs = [
        MeoulBottomTabItem(icon: MeoulIcons.bell, label: '알림'),
        MeoulBottomTabItem(
          icon: MeoulIcons.music,
          label: label,
          minLabelWidth: 200,
        ),
        MeoulBottomTabItem(icon: MeoulIcons.pin, label: '지도'),
      ];
      for (final (index, item) in tabs.indexed) {
        testWidgets('${item.label} 탭의 최소 너비와 선택 동작을 유지한다', (tester) async {
          final changes = <int>[];
          await tester.pumpWidget(
            testApp(
              MeoulBottomTabBar(
                items: tabs,
                selectedIndex: 1,
                onChanged: changes.add,
              ),
              width: 270,
            ),
          );
          expect(tester.getSize(find.text(label)).width, lessThan(200));
          final tab = find.bySemanticsLabel(item.label);
          expect(tester.getSize(tab).width, greaterThanOrEqualTo(44));
          await tester.tap(tab);
          expect(changes, [index]);
          expect(tester.takeException(), isNull);
        });
      }
    });

    for (final selected in [1, 3]) {
      testWidgets('${items[selected].label} 선택 시 보관함 알림 수를 한 번만 읽는다', (
        tester,
      ) async {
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
      });
    }
  });
}
