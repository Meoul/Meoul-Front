import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/design_system/design_system.dart';

import '../../fixture.dart';

void main() {
  group('MeoulIconButton', () {
    testWidgets('아이콘 버튼은 24 아이콘과 44 터치 영역을 가지며 이름으로 찾을 수 있다', (tester) async {
      var calls = 0;
      await tester.pumpWidget(
        testApp(
          Center(
            child: MeoulIconButton(
              icon: MeoulIcons.home,
              label: '홈으로',
              onPressed: () => calls++,
            ),
          ),
        ),
      );
      final button = find.byType(MeoulIconButton);
      expect(find.byTooltip('홈으로'), findsOneWidget);
      expect(tester.getSize(button), const Size.square(44));
      expect(tester.getSize(find.byType(MeoulIcon)), const Size.square(24));
      await tester.tapAt(tester.getTopLeft(button) + const Offset(4, 4));
      await tester.pumpAndSettle();
      expect(calls, 1);
    });

    for (final (icon, asset, label, size, origin) in const [
      (
        MeoulIcons.close,
        MeoulIcons.glassClose,
        '닫기',
        Size.square(14),
        Offset(15, 15),
      ),
      (
        MeoulIcons.share,
        MeoulIcons.glassShare,
        '공유',
        Size(16, 18),
        Offset(14, 12),
      ),
    ]) {
      testWidgets('glass / $label 도안의 위치와 터치 영역을 유지한다', (tester) async {
        var calls = 0;
        Widget sample(VoidCallback? onPressed) => testApp(
          Center(
            child: MeoulIconButton.glass(
              icon: icon,
              label: label,
              onPressed: onPressed,
            ),
          ),
        );
        await tester.pumpWidget(sample(() => calls++));
        final target = find.byType(MeoulIconButton);
        final circle = find.byType(BackdropFilter);
        final glyph = find.byType(MeoulIcon);
        expect(find.byTooltip(label), findsOneWidget);
        expect(tester.getSize(target), const Size.square(44));
        expect(tester.getSize(circle), const Size.square(36));
        expect(tester.getCenter(circle), tester.getCenter(target));
        expect(tester.widget<MeoulIcon>(glyph).icon, asset);
        expect(tester.getSize(glyph), size);
        expect(tester.getTopLeft(glyph) - tester.getTopLeft(target), origin);
        await tester.tapAt(tester.getTopLeft(target) + const Offset(3, 22));
        await tester.pumpAndSettle();
        expect(calls, 1);
        await tester.pumpWidget(sample(null));
        await tester.tap(target);
        await tester.pumpAndSettle();
        expect(calls, 1);
      });
    }
  });
}
