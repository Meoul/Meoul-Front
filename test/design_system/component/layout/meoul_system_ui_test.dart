import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/design_system/design_system.dart';

void main() {
  group('MeoulSystemUi', () {
    testWidgets('배경을 지정하지 않으면 테마가 바뀔 때 상태바도 갱신한다', (tester) async {
      final platform = tester.platformDispatcher;
      addTearDown(platform.clearPlatformBrightnessTestValue);
      platform.platformBrightnessTestValue = Brightness.light;
      await tester.pumpWidget(
        MaterialApp(
          theme: MeoulTheme.light,
          darkTheme: MeoulTheme.dark,
          home: const MeoulSystemUi(child: Scaffold()),
        ),
      );
      _expectStatusBar(Brightness.light, Brightness.dark);

      platform.platformBrightnessTestValue = Brightness.dark;
      await tester.pumpAndSettle();
      _expectStatusBar(Brightness.dark, Brightness.light);
    });

    for (final (theme, background, icons) in [
      (MeoulTheme.light, Brightness.dark, Brightness.light),
      (MeoulTheme.dark, Brightness.light, Brightness.dark),
    ]) {
      testWidgets('테마보다 지정한 배경(${background.name})을 우선하고 여백을 추가하지 않는다', (
        tester,
      ) async {
        tester.view.padding = const FakeViewPadding(top: 54, bottom: 34);
        addTearDown(tester.view.resetPadding);
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: MeoulSystemUi(
              statusBarBackgroundBrightness: background,
              child: const Scaffold(),
            ),
          ),
        );
        _expectStatusBar(background, icons);
        expect(
          tester.getRect(find.byType(Scaffold)),
          tester.getRect(find.byType(MaterialApp)),
        );
      });
    }

    testWidgets('전체 화면에서 돌아오면 이전 상단 바의 상태바 스타일을 복원한다', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: MeoulTheme.light,
          home: const Scaffold(appBar: MeoulNavBar(title: '보관함')),
        ),
      );
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      final result = navigator.push<void>(
        MaterialPageRoute(
          builder: (_) => const MeoulSystemUi(
            statusBarBackgroundBrightness: Brightness.dark,
            child: Scaffold(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      _expectStatusBar(Brightness.dark, Brightness.light);

      navigator.pop();
      await tester.pumpAndSettle();
      await result;
      _expectStatusBar(Brightness.light, Brightness.dark);
    });
  });
}

void _expectStatusBar(Brightness background, Brightness icons) {
  final style = SystemChrome.latestStyle!;
  expect(style.statusBarColor, Colors.transparent);
  expect(style.statusBarBrightness, background);
  expect(style.statusBarIconBrightness, icons);
  expect(style.systemNavigationBarColor, isNull);
  expect(style.systemNavigationBarIconBrightness, isNull);
}
