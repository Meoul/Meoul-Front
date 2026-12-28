import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/design_system/design_system.dart';

import '../../fixture.dart';

void main() {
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
