import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/design_system/design_system.dart';

import '../../fixture.dart';

void main() {
  group('MeoulBadge', () {
    testWidgets('좁은 폭에서도 배지의 기본 문구와 높이를 유지한다', (tester) async {
      await tester.pumpWidget(
        testApp(const Center(child: MeoulBadge()), width: 240),
      );
      expect(tester.getSize(find.byType(MeoulBadge)).height, 18);
      expect(find.text('NEW'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
