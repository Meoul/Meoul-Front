import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/design_system/design_system.dart';

import '../../fixture.dart';

void main() {
  final bar = find.byType(MeoulNavBar);
  final button = find.byType(MeoulIconButton);

  testWidgets('Scaffold에서 상단 안전 영역과 내비게이션 바 높이를 한 번씩 적용한다', (tester) async {
    const nav = MeoulNavBar(title: '보관함');
    expect(nav.preferredSize.height, 56);
    for (final top in [0.0, 24.0, 54.0]) {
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
    }
  });

  testWidgets('제목 없이도 44 크기의 버튼에서 뒤로가기와 닫기 요청만 전달한다', (tester) async {
    var taps = 0;
    for (final (icon, label) in [
      (MeoulIcons.chevronLeft, '뒤로가기'),
      (MeoulIcons.close, '닫기'),
    ]) {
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
    }
    expect(taps, 2);
  });

  testWidgets('C2와 E4-c의 오른쪽 칩 크기가 달라도 제목은 중앙에 놓인다', (tester) async {
    const end = Key('trailing');
    for (final (title, size) in const [
      ('교환할 노래 고르기', Size(66, 28)),
      ('call this love', Size(68, 26)),
    ]) {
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
    }
  });

  testWidgets('오른쪽 위젯의 높이가 같아도 지정한 배치에 따라 다시 정렬한다', (tester) async {
    const end = Key('trailing');
    const trailing = SizedBox(key: end, width: 70, height: 28);
    for (final placement in MeoulNavBarTrailingPlacement.values) {
      await tester.pumpWidget(
        testApp(
          MeoulNavBar.wordmark(
            trailing: trailing,
            trailingPlacement: placement,
          ),
        ),
      );
      final bounds = tester.getRect(bar);
      final child = tester.getRect(find.byKey(end));
      final centered = placement == MeoulNavBarTrailingPlacement.center;
      expect(child.top - bounds.top, centered ? 14 : 15);
      expect(bounds.right - child.right, 26);
    }
  });

  testWidgets('새 높이의 칩도 같은 기준선에 놓고 큰 위젯은 바 안에 유지한다', (tester) async {
    const end = Key('trailing');
    for (final height in [32.0, 48.0]) {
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
    }
  });

  testWidgets('좁은 폭에서 긴 제목은 좌우 동작을 가리지 않고 한 줄로 줄인다', (tester) async {
    const title = '긴 노래 제목과 가수 이름을 한 줄에 표시하는 테스트';
    const end = Key('trailing');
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
      tester.renderObject<RenderParagraph>(find.text(title)).didExceedMaxLines,
      isTrue,
    );
    await tester.tap(find.byKey(end));
    expect(taps, 1);
    expect(tester.takeException(), isNull);
  });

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
    const end = Key('trailing');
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

  testWidgets('워드마크는 두 SVG를 가운데 정렬하고 머울로 한 번만 읽는다', (tester) async {
    for (final withClose in [false, true]) {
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
    }
  });
}
