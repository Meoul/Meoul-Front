import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/design_system/design_system.dart';

import '../../fixture.dart';

void main() {
  group('MeoulOptionChip', () {
    testWidgets('C3 옵션 칩은 테두리 안에 아이콘과 두 줄의 텍스트를 배치한다', (tester) async {
      var calls = 0;
      await tester.pumpWidget(
        testApp(
          MeoulOptionChip(
            icon: MeoulIcons.optionText,
            label: '글씨',
            value: '손글씨',
            onPressed: () => calls++,
          ),
          width: 113,
        ),
      );
      final chip = find.byType(MeoulOptionChip);
      final origin = tester.getTopLeft(chip);
      final material = tester.widget<Material>(
        find.descendant(of: chip, matching: find.byType(Material)),
      );
      final shape = material.shape! as RoundedRectangleBorder;
      expect(tester.getSize(chip), const Size(113, 52));
      expect(find.byType(BackdropFilter), findsNothing);
      expect(material.color, const Color(0xFF_FFFFFF));
      expect(shape.borderRadius, BorderRadius.circular(16));
      expect(shape.side, const BorderSide(color: Color(0xFF_E5E5E5)));
      expect(
        tester.getRect(find.byType(MeoulIcon)).shift(-origin),
        const Rect.fromLTWH(12, 16, 20, 20),
      );
      expect(tester.getTopLeft(find.text('글씨')) - origin, const Offset(40, 9));
      expect(
        tester.getTopLeft(find.text('손글씨')) - origin,
        const Offset(40, 29),
      );
      expect(
        tester.widget<Text>(find.text('글씨')).style?.color,
        const Color(0xFF_141414),
      );
      expect(
        tester.widget<Text>(find.text('손글씨')).style?.color,
        const Color(0xFF_6B6B6B),
      );
      await tester.tap(find.text('손글씨'));
      await tester.pumpAndSettle();
      expect(calls, 1);
      expect(find.text('손글씨'), findsOneWidget);
    });

    for (final highlighted in [false, true]) {
      final state = highlighted ? '강조' : '기본';
      testWidgets('glass / $state 아이콘과 옵션 값을 표시하고 탭을 전달한다', (tester) async {
        var calls = 0;
        await tester.pumpWidget(
          testApp(
            MeoulOptionChip.glass(
              icon: MeoulIcons.optionSpark,
              label: '효과',
              value: '반딧불',
              highlightIcon: highlighted,
              onPressed: () => calls++,
            ),
            width: 113,
          ),
        );
        final chip = find.byType(MeoulOptionChip);
        expect(
          tester.getSize(find.byType(BackdropFilter)),
          const Size(113, 52),
        );
        expect(
          tester.widget<ClipRRect>(find.byType(ClipRRect)).borderRadius,
          BorderRadius.circular(18),
        );
        expect(
          tester.widget<MeoulIcon>(find.byType(MeoulIcon)).color,
          highlighted ? const Color(0xFF_F54822) : const Color(0xFF_FFFFFF),
        );
        for (final text in ['효과', '반딧불']) {
          expect(
            tester.widget<Text>(find.text(text)).style?.color,
            const Color(0xFF_FFFFFF),
          );
        }
        expect(
          tester.getSemantics(chip),
          isSemantics(
            label: '효과',
            value: '반딧불',
            isButton: true,
            hasTapAction: true,
          ),
        );
        await tester.tap(find.text('반딧불'));
        await tester.pumpAndSettle();
        expect(calls, 1);
        expect(find.text('반딧불'), findsOneWidget);
      });
    }

    testWidgets('옵션 칩은 큰 글자와 긴 값에 대응하고 비활성일 때 탭을 받지 않는다', (tester) async {
      await tester.pumpWidget(
        testApp(
          const MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(2)),
            child: MeoulOptionChip(
              icon: MeoulIcons.optionVinyl,
              label: '레코드판',
              value: '아주 긴 레코드판 이름',
              onPressed: null,
            ),
          ),
          width: 88,
        ),
      );
      final chip = find.byType(MeoulOptionChip);
      expect(tester.takeException(), isNull);
      expect(tester.getSize(chip).height, greaterThan(52));
      expect(
        tester.widget<Text>(find.text('아주 긴 레코드판 이름')).overflow,
        TextOverflow.ellipsis,
      );
      expect(
        tester.getSemantics(chip),
        isSemantics(isEnabled: false, hasTapAction: false),
      );
    });
  });
}
