import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/design_system/design_system.dart';

import '../../fixture.dart';

void main() {
  const cover = Key('cover');
  final row = find.byType(MeoulTrackRow);
  final surface = find.descendant(of: row, matching: find.byType(Material));
  final indicator = find.byWidgetPredicate(
    (widget) =>
        widget is Container &&
        widget.decoration is BoxDecoration &&
        (widget.decoration! as BoxDecoration).shape == BoxShape.circle,
  );
  Finder icon(MeoulIcons value) => find.byWidgetPredicate(
    (widget) => widget is MeoulIcon && widget.icon == value,
  );
  Rect localRect(WidgetTester tester, Finder target) =>
      tester.getRect(target).shift(-tester.getTopLeft(row));
  BoxDecoration circle(WidgetTester tester) =>
      tester.widget<Container>(indicator).decoration! as BoxDecoration;

  MeoulTrackRow song({
    MeoulTrackRowVariant variant = MeoulTrackRowVariant.compact,
    bool selected = false,
    bool highlighted = false,
    int? rank,
    VoidCallback? onTap = noop,
  }) => MeoulTrackRow(
    variant: variant,
    selected: selected,
    highlighted: highlighted,
    rank: rank,
    cover: const SizedBox(key: cover),
    title: 'seasons',
    artist: 'wave to earth',
    onTap: onTap,
  );

  group('MeoulTrackRow', () {
    for (final selected in [false, true]) {
      final source = selected ? '보관함' : '순위 1위';
      testWidgets('plain / $source / 곡 행의 탭을 한 번만 전달한다', (tester) async {
        var taps = 0;
        await tester.pumpWidget(
          testApp(
            MeoulTrackRow(
              title: 'seasons',
              artist: 'wave to earth',
              cover: const Placeholder(),
              selected: selected,
              rank: selected ? null : 1,
              onTap: () => taps++,
            ),
            width: 393,
          ),
        );
        expect(tester.getSize(row), const Size(393, 76));
        expect(tester.getSize(find.byType(Placeholder)), const Size.square(52));
        expect(find.text('1'), selected ? findsNothing : findsOneWidget);
        expect(
          tester.getSemantics(row),
          isSemantics(isChecked: selected, hasTapAction: true),
        );
        await tester.tapAt(tester.getCenter(row) + const Offset(170, 0));
        await tester.pumpAndSettle();
        expect(taps, 1);
      });

      final state = selected ? '선택' : '미선택';
      testWidgets('outlined / $state 상태에 맞춰 테두리와 여백을 적용한다', (tester) async {
        await tester.pumpWidget(
          testApp(
            song(variant: MeoulTrackRowVariant.outlined, selected: selected),
          ),
        );
        final inset = selected ? 1.0 : 0.0;
        final material = tester.widget<Material>(surface);
        final shape = material.shape! as RoundedRectangleBorder;
        expect(tester.getSize(row), Size(353, 76 + 2 * inset));
        expect(shape.side.width, inset);
        expect(shape.borderRadius, BorderRadius.circular(selected ? 12 : 20));
        expect(
          localRect(tester, find.byKey(cover)),
          Rect.fromLTWH(56 + inset, 12 + inset, 52, 52),
        );
        final pocket = icon(MeoulIcons.trackPocket);
        expect(
          localRect(tester, pocket),
          Rect.fromLTWH(18 + inset, 28 + inset, 20, 20),
        );
        expect(
          localRect(tester, indicator),
          Rect.fromLTWH(315 - inset, 27 + inset, 22, 22),
        );
        if (selected) {
          expect(shape.side.color, const Color(0xFF_FCC6BA));
          expect(material.color, const Color(0xFF_F3F2F7));
          expect(
            tester.widget<MeoulIcon>(pocket).color,
            const Color(0xFF_F54822),
          );
          expect(
            tester.getSize(icon(MeoulIcons.radioCheck)),
            const Size.square(13),
          );
          expect(circle(tester).boxShadow?.single.spreadRadius, 3);
        } else {
          expect(circle(tester).border?.top.color, const Color(0xFF_D1D1D1));
        }
      });
    }

    testWidgets('C2 전체 너비형은 선택해도 76을 유지하고 보관함은 검정색이다', (tester) async {
      await tester.pumpWidget(
        testApp(
          song(variant: MeoulTrackRowVariant.plain, selected: true),
          width: 393,
        ),
      );
      expect(tester.getSize(row), const Size(393, 76));
      expect(
        localRect(tester, find.byKey(cover)),
        const Rect.fromLTWH(56, 12, 52, 52),
      );
      expect(
        localRect(tester, indicator),
        const Rect.fromLTWH(355, 27, 22, 22),
      );
      expect(
        tester.widget<MeoulIcon>(icon(MeoulIcons.trackPocket)).color,
        const Color(0xFF_141414),
      );
    });

    testWidgets('D2 축소형은 보관함 아이콘 없이 48 커버와 24 선택 표시를 사용한다', (tester) async {
      await tester.pumpWidget(testApp(song(selected: true)));
      expect(tester.getSize(row), const Size(353, 64));
      expect(icon(MeoulIcons.trackPocket), findsNothing);
      expect(
        localRect(tester, find.byKey(cover)),
        const Rect.fromLTWH(8, 8, 48, 48),
      );
      expect(localRect(tester, find.text('seasons')).left, 68);
      expect(
        localRect(tester, indicator),
        const Rect.fromLTWH(319, 20, 24, 24),
      );
      expect(
        localRect(tester, icon(MeoulIcons.compactRadioCheck)),
        const Rect.fromLTWH(324, 25, 14, 14),
      );
      expect(circle(tester).boxShadow, isNull);
      expect(tester.getSemantics(row), isSemantics(isChecked: true));
    });

    testWidgets('E6 순위 행의 강조는 체크 상태와 독립적이고 탭은 부모에게 한 번만 전달한다', (tester) async {
      var calls = 0;
      await tester.pumpWidget(
        testApp(song(rank: 1, highlighted: true, onTap: () => calls++)),
      );
      expect(tester.widget<Material>(surface).color, const Color(0xFF_FEEDE9));
      expect(
        tester.getCenter(find.text('1')).dx - tester.getTopLeft(row).dx,
        15,
      );
      expect(
        localRect(tester, find.byKey(cover)),
        const Rect.fromLTWH(38, 8, 48, 48),
      );
      expect(localRect(tester, find.text('seasons')).left, 98);
      expect(
        circle(tester).border?.top,
        const BorderSide(color: Color(0xFF_B2B2B2), width: 1.6),
      );
      await tester.tap(indicator);
      await tester.pumpAndSettle();
      expect(calls, 1);
      expect(
        tester.getSemantics(row),
        isSemantics(isChecked: false, hasTapAction: true),
      );
      expect(icon(MeoulIcons.compactRadioCheck), findsNothing);
    });

    for (final highlighted in [false, true]) {
      final state = highlighted ? '강조' : '기본';
      testWidgets('compact / 다크 모드의 $state 배경에 맞춰 글자와 테두리를 표시한다', (
        tester,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: MeoulTheme.dark,
            home: Scaffold(
              body: Center(
                child: song(rank: 2, highlighted: highlighted, onTap: null),
              ),
            ),
          ),
        );
        Color? colorOf(String text) =>
            tester.widget<Text>(find.text(text)).style?.color;
        expect(
          colorOf('seasons'),
          highlighted ? const Color(0xFF_141414) : const Color(0xFF_FAFAFA),
        );
        expect(
          colorOf('wave to earth'),
          highlighted ? const Color(0xFF_6B6B6B) : const Color(0xFF_B2B2B2),
        );
        expect(circle(tester).border?.top.color, const Color(0xFF_6B6B6B));
        expect(
          tester.getSemantics(row),
          isSemantics(isEnabled: false, hasTapAction: false),
        );
      });
    }

    for (final variant in MeoulTrackRowVariant.values) {
      testWidgets('${variant.name} / 좁은 폭과 큰 글자에서도 순위와 선택 표시를 유지한다', (
        tester,
      ) async {
        await tester.pumpWidget(
          testApp(
            MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(2)),
              child: song(
                variant: variant,
                rank: 123,
                selected: true,
                highlighted: true,
              ),
            ),
            width: 240,
          ),
        );
        final title = find.text('seasons');
        expect(tester.takeException(), isNull);
        expect(tester.widget<Text>(title).overflow, TextOverflow.ellipsis);
        expect(tester.widget<Text>(title).maxLines, 1);
        expect(
          tester.getRect(title).right,
          lessThan(tester.getRect(indicator).left),
        );
        expect(
          tester.getRect(find.text('123')).right,
          lessThan(tester.getRect(find.byKey(cover)).left),
        );
        expect(
          tester.widget<Material>(surface).color,
          const Color(0xFF_F3F2F7),
        );
        expect(tester.getSemantics(row), isSemantics(isChecked: true));
      });
    }
  });
}
