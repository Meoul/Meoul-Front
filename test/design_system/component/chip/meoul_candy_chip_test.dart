import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/design_system/design_system.dart';

import '../../fixture.dart';
import 'chip_fixture.dart';

void main() {
  setUpChipFont();

  final candy = find.byType(MeoulCandyChip);
  final bar = find.byType(MeoulNavBar);
  final candySurface = find.descendant(of: candy, matching: find.byType(Ink));

  testWidgets('별사탕 칩의 충전 터치 영역은 44이고 부모가 잔액을 갱신한다', (tester) async {
    var taps = 0;
    for (final count in [10, 0]) {
      await tester.pumpWidget(
        testApp(
          MeoulNavBar(
            title: 'call this love',
            onLeadingPressed: noop,
            trailing: MeoulCandyChip(count: count, onCharge: () => taps++),
          ),
          width: 393,
        ),
      );
      final origin = tester.getTopLeft(bar);
      final plus = find.descendant(of: candy, matching: find.byType(MeoulIcon));
      expect(
        tester.getRect(candySurface).shift(-origin),
        const Rect.fromLTWH(299, 15, 68, 26),
      );
      expect(
        tester.getRect(candy).shift(-origin),
        const Rect.fromLTWH(299, 6, 68, 44),
      );
      expect(
        tester.getRect(find.byType(Image)).shift(-origin),
        const Rect.fromLTWH(304, 19, 18, 18),
      );
      expect(
        tester.getRect(plus).shift(-origin),
        const Rect.fromLTWH(348, 22, 12, 12),
      );
      expect(tester.widget<MeoulIcon>(plus).icon, MeoulIcons.plus);
      expect(
        tester.getCenter(find.text('call this love')).dx,
        tester.getCenter(bar).dx,
      );
      expect(find.bySemanticsLabel('별사탕 충전'), findsOneWidget);
      expect(
        tester.getSemantics(candy),
        isSemantics(value: '$count개 보유', isButton: true, hasTapAction: true),
      );
      await tester.tapAt(origin + const Offset(320, 8));
      await tester.tap(plus);
      expect(find.text('$count'), findsOneWidget);
    }
    expect(taps, 4);
  });

  testWidgets('다크 모드에서도 별사탕의 배경과 숫자 색을 유지한다', (tester) async {
    for (final theme in [MeoulTheme.light, MeoulTheme.dark]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: const Scaffold(
            body: Center(child: MeoulCandyChip(count: 10, onCharge: noop)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final decoration =
          tester.widget<Ink>(candySurface).decoration! as BoxDecoration;
      expect(decoration.color, const Color(0xFF_F3F2F7));
      expect(
        tester.widget<Text>(find.text('10')).style?.color,
        const Color(0xFF_B8361A),
      );
    }
  });

  testWidgets('일반형과 유리형 잔액 칩은 같은 위치에 충전 버튼을 표시하고 칩 전체가 눌린다', (tester) async {
    for (final glass in [false, true]) {
      var taps = 0;
      await tester.pumpWidget(
        testApp(
          Center(
            child: MeoulCandyChip.balance(
              count: 10,
              glass: glass,
              onCharge: () => taps++,
            ),
          ),
        ),
      );
      final surface = glass ? find.byType(BackdropFilter) : candySurface;
      final origin = tester.getTopLeft(surface);
      expect(tester.getSize(surface), const Size(79, 30));
      expect(
        tester.getRect(candy).shift(-origin),
        const Rect.fromLTWH(0, -7, 79, 44),
      );
      expect(
        tester.getRect(find.byType(Image)).shift(-origin),
        const Rect.fromLTWH(9, 6, 18, 18),
      );
      expect(tester.getCenter(find.text('+')) - origin, const Offset(64, 15));
      final countStyle = tester.widget<Text>(find.text('10')).style!;
      expect(countStyle.fontSize, 13);
      expect(countStyle.color, glass ? Colors.white : const Color(0xFF_141414));
      expect(
        tester.widget<Text>(find.text('+')).style?.color,
        glass ? const Color(0xFF_FAFAFA) : const Color(0xFF_141414),
      );
      expect(
        tester.getSemantics(candy),
        isSemantics(
          label: '별사탕 충전',
          value: '10개 보유',
          isButton: true,
          hasTapAction: true,
        ),
      );
      await tester.tapAt(origin + const Offset(18, -4));
      await tester.tap(find.text('+'));
      expect(taps, 2);
      expect(find.text('10'), findsOneWidget);
    }
  });

  testWidgets('충전 콜백이 없는 잔액 칩은 잔액만 표시하고 버튼으로 안내하지 않는다', (tester) async {
    await tester.pumpWidget(
      testApp(const Center(child: MeoulCandyChip.balance(count: 10))),
    );
    expect(tester.getSize(candy), const Size(56, 30));
    expect(find.text('10'), findsOneWidget);
    expect(find.text('+'), findsNothing);
    expect(
      find.descendant(of: candy, matching: find.byType(InkWell)),
      findsNothing,
    );
    expect(
      tester.getSemantics(candy),
      isSemantics(
        label: '별사탕 잔액',
        value: '10개 보유',
        isButton: false,
        hasTapAction: false,
      ),
    );
  });
}
