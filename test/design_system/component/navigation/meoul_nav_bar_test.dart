import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/design_system/design_system.dart';

import '../../fixture.dart';

void main() {
  final bar = find.byType(MeoulNavBar);
  final button = find.byType(MeoulIconButton);
  const end = Key('trailing');

  group('MeoulNavBar', () {
    for (final top in [0.0, 24.0, 54.0]) {
      testWidgets('상단 여백 ${top.toInt()} / 안전 영역을 한 번만 적용한다', (tester) async {
        const nav = MeoulNavBar(title: '보관함');
        expect(nav.preferredSize.height, 56);
        await tester.pumpWidget(
          MaterialApp(
            theme: MeoulTheme.light,
            home: MediaQuery(
              data: MediaQueryData(padding: EdgeInsets.only(top: top)),
              child: const Scaffold(appBar: nav, body: SizedBox.expand()),
            ),
          ),
        );
        final scaffold = tester.getRect(find.byType(Scaffold));
        expect(tester.getSize(bar).height, top + 56);
        expect(tester.getCenter(find.text('보관함')).dx, scaffold.center.dx);
        expect(tester.getCenter(find.text('보관함')).dy, closeTo(top + 28, 0.5));
        expect(button, findsNothing);
        expect(
          tester.getSemantics(find.text('보관함')),
          isSemantics(isHeader: true),
        );
      });
    }

    for (final (icon, label) in const [
      (MeoulIcons.chevronLeft, '뒤로가기'),
      (MeoulIcons.close, '닫기'),
    ]) {
      testWidgets('제목 없이도 $label 버튼이 탭을 한 번만 전달한다', (tester) async {
        var taps = 0;
        await tester.pumpWidget(
          testApp(
            MeoulNavBar(leadingIcon: icon, onLeadingPressed: () => taps++),
            width: 393,
          ),
        );
        final origin = tester.getTopLeft(bar);
        expect(tester.getSize(bar), const Size(393, 56));
        expect(
          tester.getRect(button).shift(-origin),
          const Rect.fromLTWH(10, 6, 44, 44),
        );
        expect(
          tester.getRect(find.byType(MeoulIcon)).shift(-origin),
          const Rect.fromLTWH(20, 16, 24, 24),
        );
        expect(tester.widget<MeoulIcon>(find.byType(MeoulIcon)).icon, icon);
        expect(find.byTooltip(label), findsOneWidget);
        expect(
          find.descendant(of: bar, matching: find.byType(Text)),
          findsNothing,
        );
        await tester.tapAt(origin + const Offset(13, 28));
        await tester.pumpAndSettle();
        expect(taps, 1);
      });
    }

    for (final (title, size) in const [
      ('교환할 노래 고르기', Size(66, 28)),
      ('call this love', Size(68, 26)),
    ]) {
      testWidgets('오른쪽 칩의 너비가 ${size.width.toInt()}일 때 제목을 중앙에 놓는다', (
        tester,
      ) async {
        await tester.pumpWidget(
          testApp(
            MeoulNavBar(
              title: title,
              onLeadingPressed: noop,
              trailing: SizedBox.fromSize(key: end, size: size),
              trailingPlacement: MeoulNavBarTrailingPlacement.chip,
            ),
            width: 393,
          ),
        );
        final bounds = tester.getRect(bar);
        final chip = tester.getRect(find.byKey(end));
        expect(chip.size, size);
        expect(bounds.right - chip.right, 26);
        expect(chip.top - bounds.top, 15);
        expect(tester.getCenter(find.text(title)).dx, bounds.center.dx);
        expect(tester.widget<Text>(find.text(title)).style?.fontSize, 17);
      });
    }

    for (final placement in MeoulNavBarTrailingPlacement.values) {
      testWidgets('높이가 같은 오른쪽 위젯을 ${placement.name} 배치로 다시 정렬한다', (
        tester,
      ) async {
        const trailing = SizedBox(key: end, width: 70, height: 28);
        Widget nav(MeoulNavBarTrailingPlacement value) => testApp(
          MeoulNavBar.wordmark(trailing: trailing, trailingPlacement: value),
        );
        final centered = placement == MeoulNavBarTrailingPlacement.center;
        final previous = centered
            ? MeoulNavBarTrailingPlacement.chip
            : MeoulNavBarTrailingPlacement.center;
        await tester.pumpWidget(nav(previous));
        await tester.pumpWidget(nav(placement));
        final bounds = tester.getRect(bar);
        final child = tester.getRect(find.byKey(end));
        expect(child.top - bounds.top, centered ? 14 : 15);
        expect(bounds.right - child.right, 26);
      });
    }

    for (final height in [32.0, 48.0]) {
      testWidgets('높이 ${height.toInt()}인 칩을 상단 바 안에 정렬한다', (tester) async {
        await tester.pumpWidget(
          testApp(
            MeoulNavBar(
              title: '제목',
              trailing: SizedBox(key: end, width: 64, height: height),
              trailingPlacement: MeoulNavBarTrailingPlacement.chip,
            ),
          ),
        );
        final bounds = tester.getRect(bar);
        final child = tester.getRect(find.byKey(end));
        expect(child.top - bounds.top, height == 32 ? 15 : 8);
        expect(child.bottom, lessThanOrEqualTo(bounds.bottom));
        expect(tester.getCenter(find.text('제목')).dx, bounds.center.dx);
      });
    }

    testWidgets('좁은 폭에서 긴 제목은 좌우 동작을 가리지 않고 한 줄로 줄인다', (tester) async {
      const title = '긴 노래 제목과 가수 이름을 한 줄에 표시하는 테스트';
      var taps = 0;
      await tester.pumpWidget(
        testApp(
          MeoulNavBar(
            title: title,
            onLeadingPressed: noop,
            trailing: GestureDetector(
              key: end,
              behavior: HitTestBehavior.opaque,
              onTap: () => taps++,
              child: const SizedBox(width: 68, height: 44),
            ),
          ),
          width: 270,
        ),
      );
      final label = tester.getRect(find.text(title));
      expect(label.center.dx, tester.getCenter(bar).dx);
      expect(label.left, greaterThan(tester.getRect(button).right));
      expect(label.right, lessThan(tester.getRect(find.byKey(end)).left));
      expect(
        tester
            .renderObject<RenderParagraph>(find.text(title))
            .didExceedMaxLines,
        isTrue,
      );
      await tester.tap(find.byKey(end));
      expect(taps, 1);
      expect(tester.takeException(), isNull);
    });

    for (final wordmark in [false, true]) {
      final type = wordmark ? '워드마크' : '일반';

      testWidgets('$type / 상단 안전 영역까지 상태바 배경 밝기를 적용한다', (tester) async {
        tester.view.padding = const FakeViewPadding(top: 54);
        addTearDown(tester.view.resetPadding);
        final appBar = wordmark
            ? const MeoulNavBar.wordmark(
                statusBarBackgroundBrightness: Brightness.dark,
              )
            : const MeoulNavBar(
                title: '보관함',
                statusBarBackgroundBrightness: Brightness.dark,
              );
        await tester.pumpWidget(
          MaterialApp(
            theme: MeoulTheme.light,
            home: Scaffold(appBar: appBar),
          ),
        );
        expect(SystemChrome.latestStyle?.statusBarBrightness, Brightness.dark);
        expect(
          SystemChrome.latestStyle?.statusBarIconBrightness,
          Brightness.light,
        );
      });

      MeoulNavBar nav({VoidCallback? onPressed, String? label}) => wordmark
          ? MeoulNavBar.wordmark(
              leadingIcon: MeoulIcons.more,
              leadingLabel: label,
              onLeadingPressed: onPressed,
            )
          : MeoulNavBar(
              leadingIcon: MeoulIcons.more,
              leadingLabel: label,
              onLeadingPressed: onPressed,
            );

      test('$type / 추가 아이콘을 표시할 때 생성자에서 라벨 누락을 확인한다', () {
        expect(() => nav(onPressed: noop), throwsAssertionError);
        expect(() => nav(onPressed: noop, label: ''), throwsAssertionError);
      });

      testWidgets('$type / 버튼이 없으면 라벨이 필요 없고 표시할 때 지정한 라벨을 쓴다', (tester) async {
        await tester.pumpWidget(testApp(nav()));
        expect(button, findsNothing);
        await tester.pumpWidget(testApp(nav(onPressed: noop, label: '더보기')));
        expect(find.byTooltip('더보기'), findsOneWidget);
      });
    }

    testWidgets('배경에 맞춰 전경색을 바꾸고 추가 아이콘의 접근성 이름을 지정한다', (tester) async {
      const color = Color(0xFF_FAFAFA);
      await tester.pumpWidget(
        testApp(
          const MeoulNavBar(
            title: '여정',
            leadingIcon: MeoulIcons.more,
            leadingLabel: '더보기',
            onLeadingPressed: noop,
            foregroundColor: color,
          ),
        ),
      );
      expect(find.byTooltip('더보기'), findsOneWidget);
      expect(tester.widget<MeoulIcon>(find.byType(MeoulIcon)).color, color);
      expect(tester.widget<Text>(find.text('여정')).style?.color, color);
    });

    testWidgets('오른쪽 위젯이 가용 폭을 채워도 제목과 겹치지 않는다', (tester) async {
      await tester.pumpWidget(
        testApp(
          const MeoulNavBar(
            title: '설정',
            onLeadingPressed: noop,
            trailing: SizedBox(key: end, width: double.infinity, height: 44),
          ),
          width: 320,
        ),
      );
      final label = tester.getRect(find.text('설정'));
      expect(label.width, greaterThan(0));
      expect(label.center.dx, tester.getCenter(bar).dx);
      expect(label.right, lessThan(tester.getRect(find.byKey(end)).left));
    });

    for (final withClose in [false, true]) {
      final action = withClose ? '닫기 버튼 있음' : '닫기 버튼 없음';
      testWidgets('워드마크 / $action / 로고를 가운데 놓고 한 번만 읽는다', (tester) async {
        await tester.pumpWidget(
          testApp(
            MeoulNavBar.wordmark(
              leadingIcon: MeoulIcons.close,
              onLeadingPressed: withClose ? noop : null,
            ),
            width: 393,
          ),
        );
        await tester.pumpAndSettle();
        final mark = find.bySemanticsLabel('머울');
        expect(mark, findsOneWidget);
        expect(tester.getSemantics(mark), isSemantics(isHeader: true));
        final parts = find.descendant(
          of: mark,
          matching: find.byType(SvgPicture),
        );
        expect(parts, findsNWidgets(2));
        final symbol = tester.getRect(parts.first);
        final word = tester.getRect(parts.last);
        expect(symbol.height, closeTo(16, 0.1));
        expect(word.height, closeTo(10.4, 0.1));
        expect(word.left - symbol.right, closeTo(5.6, 0.01));
        expect(
          (symbol.left + word.right) / 2,
          closeTo(tester.getCenter(bar).dx, 0.1),
        );
        expect(button, withClose ? findsOneWidget : findsNothing);
      });
    }
  });
}
