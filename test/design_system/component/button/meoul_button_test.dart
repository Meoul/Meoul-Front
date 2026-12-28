import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/design_system/design_system.dart';

import '../../fixture.dart';

void main() {
  final button = find.byType(MeoulButton);
  final surface = find.descendant(of: button, matching: find.byType(Material));

  Future<void> checkSizeAndTap(
    WidgetTester tester,
    MeoulButtonVariant variant,
    MeoulButtonSize size, {
    required bool enabled,
  }) async {
    var calls = 0;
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
      isSemantics(isButton: true, isEnabled: enabled, hasTapAction: enabled),
    );
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(calls, enabled ? 1 : 0);
  }

  group('MeoulButton', () {
    for (final variant in MeoulButtonVariant.values) {
      for (final size in MeoulButtonSize.values) {
        for (final enabled in [true, false]) {
          final state = enabled ? '활성' : '비활성';
          testWidgets(
            '${variant.name} / ${size.name} / $state',
            (tester) =>
                checkSizeAndTap(tester, variant, size, enabled: enabled),
          );
        }
      }
    }

    testWidgets('기본 하단 버튼은 단색 배경과 굵은 라벨을 사용한다', (tester) async {
      await tester.pumpWidget(
        testApp(const MeoulButton(label: '다음', onPressed: noop)),
      );
      final action = tester.widget<Material>(surface);
      expect(tester.getSize(surface), const Size(353, 56));
      expect(action.color, const Color(0xFF_1C1C1E));
      expect(action.textStyle?.fontSize, 17);
      expect(action.textStyle?.fontWeight, FontWeight.w700);
    });

    for (final size in const [
      MeoulButtonSize.large,
      MeoulButtonSize.medium,
      MeoulButtonSize.small,
    ]) {
      testWidgets('${size.name} 크기에 맞는 라벨 서체를 사용한다', (tester) async {
        await tester.pumpWidget(
          testApp(MeoulButton(label: '가져가기', size: size, onPressed: noop)),
        );
        final style = tester.widget<Material>(surface).textStyle;
        expect(style?.fontSize, size == MeoulButtonSize.small ? 13 : 15);
        expect(style?.fontWeight, FontWeight.w500);
      });
    }

    group('step', () {
      for (final width in [345.0, 353.0]) {
        for (final enabled in [false, true]) {
          final state = enabled ? '활성' : '비활성';
          testWidgets('너비 ${width.toInt()} / $state', (tester) async {
            var taps = 0;
            await tester.pumpWidget(
              testApp(
                MeoulButton.step(
                  label: '다음',
                  onPressed: enabled ? () => taps++ : null,
                ),
                width: width,
              ),
            );
            await tester.pumpAndSettle();
            final material = tester.widget<Material>(surface);
            expect(tester.getSize(surface), Size(width, enabled ? 56 : 52));
            expect(material.shape, isA<StadiumBorder>());
            expect(
              material.color,
              enabled ? const Color(0xFF_1C1C1E) : const Color(0x33_F2F2F2),
            );
            expect(material.textStyle?.fontSize, enabled ? 17 : 15);
            expect(
              material.textStyle?.fontWeight,
              enabled ? FontWeight.w700 : FontWeight.w500,
            );
            expect(
              material.textStyle?.color,
              enabled ? Colors.white : const Color(0xFF_B2B2B2),
            );
            await tester.tap(button);
            await tester.pumpAndSettle();
            expect(taps, enabled ? 1 : 0);
          });
        }
      }
    });

    testWidgets('기본 하단 버튼은 비활성일 때도 높이 56을 유지한다', (tester) async {
      await tester.pumpWidget(
        testApp(const MeoulButton(label: '다음', onPressed: null)),
      );
      await tester.pumpAndSettle();
      expect(tester.getSize(surface), const Size(353, 56));
      expect(tester.widget<Material>(surface).color, const Color(0x1F_767680));
    });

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
      testWidgets('${variant.name} 버튼의 눌림과 비활성 색을 구분한다', (tester) async {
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
      });
    }
  });
}
