import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/design_system/design_system.dart';

void main() {
  final light = MeoulTheme.light.extension<MeoulColors>()!;
  final dark = MeoulTheme.dark.extension<MeoulColors>()!;

  test('고정된 보조 색상과 테마에 따라 달라지는 텍스트 색상을 구분한다', () {
    for (final colors in [light, dark]) {
      expect(colors.contentMuted, const Color(0xFF_8C8C8C));
      expect(colors.tabBarInactive, const Color(0xFF_6B6B6B));
      expect(colors.radioBorder, const Color(0xFF_D1D1D1));
      expect(colors.buttonDisabledLabel, const Color(0xFF_B2B2B2));
    }
    expect(light.textSecondary, const Color(0xFF_6B6B6B));
    expect(dark.textSecondary, const Color(0xFF_B2B2B2));
  });

  testWidgets('기본 탭과 평면 탭의 비활성 라벨은 각자의 테마 색상을 따른다', (tester) async {
    final colors = light.copyWith(contentMuted: light.brandPrimary);
    await tester.pumpWidget(
      MaterialApp(
        theme: MeoulTheme.light.copyWith(extensions: [colors]),
        home: Scaffold(
          body: Column(
            children: [
              for (final flat in [false, true])
                MeoulSegmentTab(
                  labels: ['선택', flat ? '평면' : '기본'],
                  selectedIndex: 0,
                  onChanged: (_) {},
                  flat: flat,
                ),
            ],
          ),
        ),
      ),
    );

    Color? labelColor(String label) =>
        tester.widget<Text>(find.text(label)).style?.color;
    expect(labelColor('평면'), light.brandPrimary);
    expect(labelColor('기본'), light.textSecondary);
  });
}
