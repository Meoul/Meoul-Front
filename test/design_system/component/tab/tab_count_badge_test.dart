import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/design_system/design_system.dart';

import '../../fixture.dart';

void main() {
  group('TabCountBadge', () {
    Widget tabs(int count) => testApp(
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
    );

    for (final (previous, count) in const [(0, 12), (12, 0)]) {
      testWidgets('알림 $previous개에서 $count개로 바뀌면 양쪽 탭의 배지를 갱신한다', (
        tester,
      ) async {
        await tester.pumpWidget(tabs(previous));
        await tester.pumpWidget(tabs(count));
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
      });
    }
  });
}
