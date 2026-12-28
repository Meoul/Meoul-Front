import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/design_system/design_system.dart';

import '../../fixture.dart';
import 'chip_fixture.dart';

void main() {
  setUpChipFont();

  final timer = find.byType(MeoulTimerChip);
  final bar = find.byType(MeoulNavBar);

  group('MeoulTimerChip', () {
    for (final (remaining, label, spoken) in const [
      (Duration(minutes: 4, seconds: 41), '4:41', '4분 41초'),
      (Duration(hours: 1, seconds: 3), '60:03', '60분 3초'),
      (Duration(seconds: 5), '0:05', '0분 5초'),
      (Duration.zero, '0:00', '0분 0초'),
      (Duration(seconds: -1), '0:00', '0분 0초'),
    ]) {
      testWidgets('${remaining.inSeconds}초를 $label 형식으로 표시한다', (tester) async {
        await tester.pumpWidget(testApp(MeoulTimerChip(remaining: remaining)));
        await tester.pump(const Duration(seconds: 1));
        expect(find.text(label), findsOneWidget);
        expect(find.bySemanticsLabel('남은 시간'), findsOneWidget);
        expect(
          tester.getSemantics(timer),
          isSemantics(value: spoken, isButton: false),
        );
      });
    }

    testWidgets('C2 타이머는 제목의 중앙을 유지하고 시계와 남은 시간을 함께 표시한다', (tester) async {
      await tester.pumpWidget(
        testApp(
          const MeoulNavBar(
            title: '교환할 노래 고르기',
            onLeadingPressed: noop,
            trailing: MeoulTimerChip(
              remaining: Duration(minutes: 4, seconds: 41),
            ),
            trailingPlacement: MeoulNavBarTrailingPlacement.chip,
          ),
          width: 393,
        ),
      );
      final origin = tester.getTopLeft(bar);
      final clock = find.descendant(
        of: timer,
        matching: find.byType(MeoulIcon),
      );
      expect(
        tester.getRect(timer).shift(-origin),
        const Rect.fromLTWH(301, 15, 66, 28),
      );
      expect(
        tester.getRect(clock).shift(-origin),
        const Rect.fromLTWH(313, 22, 14, 14),
      );
      expect(tester.widget<MeoulIcon>(clock).icon, MeoulIcons.clock);
      expect(
        tester.getCenter(find.text('교환할 노래 고르기')).dx,
        tester.getCenter(bar).dx,
      );
      expect(
        tester.widget<Text>(find.text('4:41')).style?.color,
        const Color(0xFF_006C76),
      );
    });
  });
}
