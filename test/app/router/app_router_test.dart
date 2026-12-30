import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:meoul/app/app.dart';
import 'package:meoul/app/router/app_routes.dart';
import 'package:meoul/app/router/placeholder_screen.dart';
import 'package:meoul/app/router/x9_not_found_screen.dart';
import 'package:meoul/design_system/design_system.dart';

void main() {
  final tabBar = find.byType(MeoulBottomTabBar);

  Finder screen(String title) => find.widgetWithText(PlaceholderScreen, title);

  Future<void> tapTab(WidgetTester tester, MeoulIcons icon) async {
    await tester.tap(
      find.descendant(
        of: tabBar,
        matching: find.byWidgetPredicate(
          (widget) => widget is MeoulIcon && widget.icon == icon,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final (icon, title) in const [
    (MeoulIcons.pocket, '보관함'),
    (MeoulIcons.journey, '여정'),
    (MeoulIcons.settings, '설정'),
  ]) {
    testWidgets('$title 탭을 누르면 $title 화면으로 이동한다', (tester) async {
      await tester.pumpWidget(const MeoulApp());
      expect(screen('홈'), findsOneWidget);

      await tapTab(tester, icon);

      expect(screen(title), findsOneWidget);
      expect(screen('홈'), findsNothing);
      expect(tabBar, findsOneWidget);
    });
  }

  testWidgets('다른 탭에 다녀와도 이전 탭의 화면을 유지한다', (tester) async {
    await tester.pumpWidget(const MeoulApp());
    await tapTab(tester, MeoulIcons.pocket);
    final before = tester.element(screen('보관함'));

    await tapTab(tester, MeoulIcons.settings);
    await tapTab(tester, MeoulIcons.pocket);

    expect(tester.element(screen('보관함')), same(before));
  });

  testWidgets('뒤로가기를 누르면 홈 탭으로 가고 홈에서는 앱을 나간다', (tester) async {
    var exitCount = 0;
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'SystemNavigator.pop') exitCount++;
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
    await tester.pumpWidget(const MeoulApp());
    await tapTab(tester, MeoulIcons.journey);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(screen('홈'), findsOneWidget);
    expect(exitCount, 0);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(exitCount, 1);
  });

  testWidgets('로그인 화면에는 하단 탭 바가 없다', (tester) async {
    await tester.pumpWidget(const MeoulApp());

    const LoginRoute().go(tester.element(screen('홈')));
    await tester.pumpAndSettle();

    expect(screen('로그인'), findsOneWidget);
    expect(tabBar, findsNothing);
  });

  testWidgets('잘못된 경로는 안내 화면을 보여주고 홈으로 돌아갈 수 있다', (tester) async {
    await tester.pumpWidget(const MeoulApp());

    tester.element(screen('홈')).go('/unknown');
    await tester.pumpAndSettle();
    expect(find.byType(NotFoundScreen), findsOneWidget);

    await tester.tap(find.text('홈으로'));
    await tester.pumpAndSettle();
    expect(screen('홈'), findsOneWidget);
  });

  testWidgets('잘못된 경로 안내 화면에서 뒤로가기를 누르면 홈으로 이동한다', (tester) async {
    await tester.pumpWidget(const MeoulApp());
    tester.element(screen('홈')).go('/unknown');
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(screen('홈'), findsOneWidget);
    expect(find.byType(NotFoundScreen), findsNothing);
  });
}
