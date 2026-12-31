import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/design_system/design_system.dart';

import '../../fixture.dart';

const _content = Key('content');

void main() {
  for (final (label, size, padding) in const [
    ('여백 없음', Size(360, 800), FakeViewPadding()),
    ('상단만', Size(360, 800), FakeViewPadding(top: 24)),
    ('상하단', Size(393, 852), FakeViewPadding(top: 54, bottom: 34)),
    ('가로', Size(852, 393), FakeViewPadding(left: 54, right: 24, bottom: 21)),
  ]) {
    group('SafeArea / $label', () {
      for (final (nav, tabs) in const [
        (false, false),
        (true, false),
        (false, true),
        (true, true),
      ]) {
        testWidgets('상단 바 $nav / 하단 탭 바 $tabs / 여백을 한 번씩 적용한다', (tester) async {
          tester.view
            ..devicePixelRatio = 1
            ..physicalSize = size
            ..viewPadding = padding
            ..padding = padding;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            MaterialApp(
              theme: MeoulTheme.light,
              home: _screen(nav: nav, tabs: tabs),
            ),
          );

          final content = tester.getRect(find.byKey(_content));
          expect(content.left, padding.left);
          expect(content.right, size.width - padding.right);
          expect(
            content.top,
            padding.top + (nav ? MeoulLayout.navBarHeight : 0),
          );
          const tabHeight =
              MeoulLayout.tabBarHeight + MeoulLayout.tabBarSafeAreaGap;
          expect(
            content.bottom,
            size.height - padding.bottom - (tabs ? tabHeight : 0),
          );
          if (nav) {
            expect(
              tester.getRect(find.byType(MeoulNavBar)).bottom,
              content.top,
            );
          }
          if (tabs) {
            expect(
              tester.getRect(find.byType(MeoulBottomTabBar)).top,
              content.bottom,
            );
          }
        });
      }
    });
  }
}

Widget _screen({required bool nav, required bool tabs}) {
  final scaffold = Scaffold(
    appBar: nav ? const MeoulNavBar(title: '보관함') : null,
    body: const SafeArea(child: SizedBox.expand(key: _content)),
  );
  final page = nav ? scaffold : MeoulSystemUi(child: scaffold);
  if (!tabs) return page;

  // 앱의 TabShell처럼 바깥 Scaffold가 탭 바를 소유한다.
  return Scaffold(
    extendBody: true,
    bottomNavigationBar: MeoulBottomTabBar(
      items: bottomTabs(),
      selectedIndex: 0,
      onChanged: (_) {},
    ),
    body: page,
  );
}
