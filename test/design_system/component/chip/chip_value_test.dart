import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/design_system/design_system.dart';

import '../../fixture.dart';
import 'chip_fixture.dart';

void main() {
  setUpChipFont();

  final bar = find.byType(MeoulNavBar);

  group('ChipValue', () {
    for (final (name, chip) in const [
      ('타이머', MeoulTimerChip(remaining: Duration(minutes: 125, seconds: 52))),
      ('상단 바 별사탕', MeoulCandyChip(count: 12345678, onCharge: noop)),
      (
        '충전 가능한 유리형 잔액',
        MeoulCandyChip.balance(count: 12345678, onCharge: noop, glass: true),
      ),
      ('잔액 전용', MeoulCandyChip.balance(count: 12345678)),
    ]) {
      testWidgets('$name / 좁은 상단 바에서 긴 숫자가 제목과 겹치지 않는다', (tester) async {
        await tester.pumpWidget(
          testApp(
            MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(2)),
              child: MeoulNavBar(title: '긴 제목 테스트', trailing: chip),
            ),
            width: 270,
          ),
        );
        final label = tester.getRect(find.text('긴 제목 테스트'));
        expect(
          label.right,
          lessThan(tester.getTopLeft(find.byWidget(chip)).dx),
        );
        expect(label.center.dx, tester.getCenter(bar).dx);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
