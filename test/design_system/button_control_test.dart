import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/design_system/design_system.dart';

import 'fixture.dart';

void main() {
  testWidgets('버튼은 부모의 너비와 크기별 높이를 따르고 활성 상태에서만 동작한다', (tester) async {
    var calls = 0;
    for (final size in MeoulButtonSize.values) {
      for (final variant in MeoulButtonVariant.values) {
        for (final enabled in [true, false]) {
          await tester.pumpWidget(
            testApp(
              MeoulButton(
                label: '가져가기',
                variant: variant,
                size: size,
                onPressed: enabled ? () => calls++ : null,
              ),
            ),
          );
          final button = find.byType(MeoulButton);
          expect(
            tester.getSize(button),
            Size(353, size == MeoulButtonSize.large ? 56 : 48),
          );
          expect(
            tester.getSemantics(find.text('가져가기')),
            isSemantics(
              isButton: true,
              isEnabled: enabled,
              hasTapAction: enabled,
            ),
          );
          final before = calls;
          await tester.tap(button);
          await tester.pumpAndSettle();
          expect(calls, before + (enabled ? 1 : 0));
        }
      }
    }
  });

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

  testWidgets('옵션 칩은 현재 값을 표시하고 열기 요청만 전달한다', (tester) async {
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
    expect(tester.getSize(find.byType(MeoulOptionChip)), const Size(113, 48));
    await tester.tap(find.text('손글씨'));
    await tester.pumpAndSettle();
    expect(calls, 1);
    expect(find.text('손글씨'), findsOneWidget);
  });

  testWidgets('라디오의 터치 영역과 선택 상태는 독립적이며 부모가 상태를 갱신한다', (tester) async {
    var calls = 0;
    Widget radio(bool selected) => testApp(
      Center(
        child: MeoulRadio(
          selected: selected,
          label: '항목',
          onPressed: () => calls++,
        ),
      ),
    );
    await tester.pumpWidget(radio(false));
    final control = find.byType(MeoulRadio);
    expect(tester.getSize(control), const Size.square(44));
    await tester.tap(control);
    expect(calls, 1);
    expect(tester.getSemantics(control), isSemantics(isChecked: false));
    await tester.pumpWidget(radio(true));
    expect(
      tester.getSemantics(control),
      isSemantics(label: '항목', isChecked: true),
    );
  });
}
