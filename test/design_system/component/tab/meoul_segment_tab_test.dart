import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/design_system/design_system.dart';

import '../../fixture.dart';

void main() {
  group('MeoulSegmentTab', () {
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
      final boxes = find.descendant(
        of: tab,
        matching: find.byType(DecoratedBox),
      );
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
      final inactive =
          tester.widget<Ink>(items.last).decoration as BoxDecoration;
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

    for (final flat in [false, true]) {
      final label = flat ? '평면' : '기본';
      testWidgets('$label 탭의 비활성 라벨은 지정된 테마 색상을 따른다', (tester) async {
        final light = MeoulTheme.light.extension<MeoulColors>()!;
        final colors = light.copyWith(contentMuted: light.brandPrimary);
        await tester.pumpWidget(
          MaterialApp(
            theme: MeoulTheme.light.copyWith(extensions: [colors]),
            home: Scaffold(
              body: MeoulSegmentTab(
                labels: ['선택', label],
                selectedIndex: 0,
                onChanged: (_) {},
                flat: flat,
              ),
            ),
          ),
        );
        expect(
          tester.widget<Text>(find.text(label)).style?.color,
          flat ? light.brandPrimary : light.textSecondary,
        );
      });
    }
  });
}
