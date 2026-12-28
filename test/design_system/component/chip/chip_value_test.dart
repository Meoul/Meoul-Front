import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/design_system/design_system.dart';

import '../../fixture.dart';
import 'chip_fixture.dart';

void main() {
  setUpChipFont();

  final bar = find.byType(MeoulNavBar);

  testWidgets('좁은 상단 바에서도 긴 숫자가 제목과 겹치지 않는다', (tester) async {
    for (final chip in const [
      MeoulTimerChip(remaining: Duration(minutes: 125, seconds: 52)),
      MeoulCandyChip(count: 12345678, onCharge: noop),
      MeoulCandyChip.balance(count: 12345678, onCharge: noop, glass: true),
      MeoulCandyChip.balance(count: 12345678),
    ]) {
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
      expect(label.right, lessThan(tester.getTopLeft(find.byWidget(chip)).dx));
      expect(label.center.dx, tester.getCenter(bar).dx);
      expect(tester.takeException(), isNull);
    }
  });
}
