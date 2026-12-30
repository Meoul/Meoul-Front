import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/design_system/design_system.dart';

import '../../fixture.dart';

void main() {
  group('MeoulDatePlace', () {
    testWidgets('날짜와 긴 장소명을 좁은 폭에 한 줄로 표시한다', (tester) async {
      await tester.pumpWidget(
        testApp(
          const MeoulDatePlace(
            date: '2026. 9. 29',
            place: '뚝섬한강공원 수변무대 앞 벤치가 있는 곳',
          ),
          width: 240,
        ),
      );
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
  });
}
