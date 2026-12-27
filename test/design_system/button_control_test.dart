import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/design_system/design_system.dart';

import 'fixture.dart';

void main() {
  final button = find.byType(MeoulButton);
  final surface = find.descendant(of: button, matching: find.byType(Material));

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
          final height = switch (size) {
            MeoulButtonSize.action || MeoulButtonSize.sheet => 56.0,
            MeoulButtonSize.large => 52.0,
            MeoulButtonSize.medium => 44.0,
            MeoulButtonSize.small => 36.0,
          };
          expect(tester.getSize(surface), Size(353, height));
          expect(tester.getSize(button).height, greaterThanOrEqualTo(44));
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

  testWidgets('기본 하단 버튼은 단색이고 일반 버튼과 라벨 크기가 다르다', (tester) async {
    await tester.pumpWidget(
      testApp(const MeoulButton(label: '다음', onPressed: noop)),
    );
    final action = tester.widget<Material>(surface);
    expect(tester.getSize(surface), const Size(353, 56));
    expect(action.color, const Color(0xFF_1C1C1E));
    expect(action.textStyle?.fontSize, 17);
    expect(action.textStyle?.fontWeight, FontWeight.w700);
    for (final size in [
      MeoulButtonSize.large,
      MeoulButtonSize.medium,
      MeoulButtonSize.small,
    ]) {
      await tester.pumpWidget(
        testApp(MeoulButton(label: '가져가기', size: size, onPressed: noop)),
      );
      final style = tester.widget<Material>(surface).textStyle;
      expect(style?.fontSize, size == MeoulButtonSize.small ? 13 : 15);
      expect(style?.fontWeight, FontWeight.w500);
    }
  });

  testWidgets('일반 버튼은 누르는 동안만 눌림 색으로 바뀌며 비활성 색을 구분한다', (tester) async {
    const frost = Color(0x1F_767680);
    for (final (variant, normal, pressed, disabled) in const [
      (
        MeoulButtonVariant.primary,
        Color(0xFF_1C1C1E),
        Color(0xFF_3A3A3C),
        frost,
      ),
      (MeoulButtonVariant.secondary, frost, Color(0x33_767680), frost),
      (
        MeoulButtonVariant.ghost,
        Colors.transparent,
        Color(0xFF_FAFAFA),
        Colors.transparent,
      ),
    ]) {
      Widget sample(VoidCallback? onPressed) => testApp(
        MeoulButton(
          label: '가져가기',
          size: MeoulButtonSize.medium,
          variant: variant,
          onPressed: onPressed,
        ),
      );
      await tester.pumpWidget(sample(noop));
      expect(tester.widget<Material>(surface).color, normal);
      final gesture = await tester.startGesture(tester.getCenter(button));
      await tester.pumpAndSettle();
      expect(tester.widget<Material>(surface).color, pressed);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(tester.widget<Material>(surface).color, normal);
      await tester.pumpWidget(sample(null));
      await tester.pumpAndSettle();
      expect(tester.widget<Material>(surface).color, disabled);
      expect(
        tester.widget<Material>(surface).textStyle?.color,
        const Color(0xFF_B2B2B2),
      );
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

  testWidgets('글래스 닫기·공유는 도안별 위치와 원형 36, 터치 영역 44를 유지한다', (tester) async {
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
    }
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
