import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/design_system/design_system.dart';

void main() {
  final light = MeoulTheme.light.extension<MeoulColors>()!;
  final dark = MeoulTheme.dark.extension<MeoulColors>()!;

  group('MeoulColors', () {
    for (final (name, colors, secondary) in [
      ('light', light, const Color(0xFF_6B6B6B)),
      ('dark', dark, const Color(0xFF_B2B2B2)),
    ]) {
      test('$name / 고정 보조 색상과 테마별 텍스트 색상을 구분한다', () {
        expect(colors.contentMuted, const Color(0xFF_8C8C8C));
        expect(colors.tabBarInactive, const Color(0xFF_6B6B6B));
        expect(colors.radioBorder, const Color(0xFF_D1D1D1));
        expect(colors.buttonDisabledLabel, const Color(0xFF_B2B2B2));
        expect(colors.textSecondary, secondary);
      });
    }
  });
}
