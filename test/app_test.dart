import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/app/app.dart';
import 'package:meoul/design_system/design_system.dart';

void main() {
  testWidgets('앱이 뜬다', (tester) async {
    await tester.pumpWidget(const MeoulApp());
    expect(find.byType(MeoulBottomTabBar), findsOneWidget);
  });

  testWidgets('시스템 모드를 바꾸면 머울 색상과 Material 테마가 함께 바뀐다', (tester) async {
    final platform = tester.platformDispatcher;
    addTearDown(platform.clearPlatformBrightnessTestValue);
    platform.platformBrightnessTestValue = Brightness.light;
    await tester.pumpWidget(const MeoulApp());

    void expectTheme(Brightness brightness, Color surface, Color text) {
      final context = tester.element(find.byType(Scaffold).first);
      final theme = Theme.of(context);
      expect(theme.brightness, brightness);
      expect(context.colors.bgSurface, surface);
      expect(context.colors.textPrimary, text);
      expect(theme.scaffoldBackgroundColor, surface);
      expect(theme.colorScheme.primary, context.colors.brandPrimary);
      expect(theme.colorScheme.onInverseSurface, surface);
      expect(theme.colorScheme.inverseSurface, isNot(surface));
      expect(theme.textTheme.bodyMedium?.color, text);
      expect(theme.textTheme.bodyMedium?.fontFamily, 'Pretendard');
    }

    expectTheme(
      Brightness.light,
      const Color(0xFFFFFFFF),
      const Color(0xFF141414),
    );
    platform.platformBrightnessTestValue = Brightness.dark;
    await tester.pumpAndSettle();
    expectTheme(
      Brightness.dark,
      const Color(0xFF0E0C13),
      const Color(0xFFFAFAFA),
    );
  });
}
