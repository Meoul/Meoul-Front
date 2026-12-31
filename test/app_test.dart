import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/app/app.dart';
import 'package:meoul/design_system/design_system.dart';

void main() {
  testWidgets('앱이 뜬다', (tester) async {
    await tester.pumpWidget(const MeoulApp());
    expect(find.byType(MeoulBottomTabBar), findsOneWidget);
  });

  for (final (theme, opposite) in const [
    (Brightness.light, Brightness.dark),
    (Brightness.dark, Brightness.light),
  ]) {
    testWidgets('${theme.name} / 전체 화면에서 상단 바 없는 홈으로 돌아오면 상태바를 복원한다', (
      tester,
    ) async {
      final platform = tester.platformDispatcher;
      addTearDown(platform.clearPlatformBrightnessTestValue);
      platform.platformBrightnessTestValue = theme;
      tester.view.padding = const FakeViewPadding(top: 54);
      addTearDown(tester.view.resetPadding);

      await tester.pumpWidget(const MeoulApp());
      await tester.pumpAndSettle();
      final tabs = find.byType(MeoulBottomTabBar);
      final navigator = Navigator.of(tester.element(tabs), rootNavigator: true);
      _expectStatusBar(theme, icons: opposite);

      final result = navigator.push<void>(
        MaterialPageRoute(
          builder: (context) => MeoulSystemUi(
            statusBarBackgroundBrightness: opposite,
            child: Scaffold(backgroundColor: context.colors.bgInverse),
          ),
        ),
      );
      await tester.pumpAndSettle();
      _expectStatusBar(opposite, icons: theme);

      navigator.pop();
      await tester.pumpAndSettle();
      await result;
      expect(tabs, findsOneWidget);
      _expectStatusBar(theme, icons: opposite);
    });
  }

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

void _expectStatusBar(Brightness background, {required Brightness icons}) {
  expect(SystemChrome.latestStyle?.statusBarIconBrightness, icons);
  expect(SystemChrome.latestStyle?.statusBarBrightness, background);
}
