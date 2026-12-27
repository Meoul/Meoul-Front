import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/design_system/design_system.dart';

import 'fixture.dart';

void main() {
  testWidgets('곡 행은 순위와 보관함을 구분하고 전체를 한 번의 선택으로 처리한다', (tester) async {
    var taps = 0;
    for (final selected in [false, true]) {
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
      final row = find.byType(MeoulTrackRow);
      expect(tester.getSize(row), const Size(393, 76));
      expect(tester.getSize(find.byType(Placeholder)), const Size.square(52));
      expect(find.text('1'), selected ? findsNothing : findsOneWidget);
      expect(
        tester.getSemantics(row),
        isSemantics(isChecked: selected, hasTapAction: true),
      );
      await tester.tapAt(tester.getCenter(row) + const Offset(170, 0));
      await tester.pumpAndSettle();
    }
    expect(taps, 2);
  });

  testWidgets('선택한 곡 카드, 배지, 날짜와 긴 장소명을 좁은 폭에 표시한다', (tester) async {
    await tester.pumpWidget(
      testApp(
        const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            MeoulSelectedTrackCard(
              cover: Placeholder(),
              title: '이름이 아주 긴 앨범의 타이틀 곡',
              artist: '가수',
              label: '선택한 노래 · 내 보관함',
            ),
            MeoulBadge(),
            MeoulDatePlace(
              date: '2026. 9. 29',
              place: '뚝섬한강공원 수변무대 앞 벤치가 있는 곳',
            ),
          ],
        ),
        width: 240,
      ),
    );
    expect(tester.getSize(find.byType(Placeholder)), const Size.square(40));
    expect(tester.getSize(find.byType(MeoulSelectedTrackCard)).height, 64);
    expect(tester.getSize(find.byType(MeoulBadge)).height, 18);
    expect(tester.getSize(find.byType(MeoulDatePlace)).height, 19);
    expect(find.text('NEW'), findsOneWidget);
    expect(find.textContaining(' — 가수'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('세그먼트는 선택값과 알림을 구분하고 누른 탭의 인덱스를 전달한다', (tester) async {
    final changes = <int>[];
    await tester.pumpWidget(
      testApp(
        MeoulSegmentTab(
          labels: const ['노래 4', '쪽지 24'],
          selectedIndex: 0,
          badgeIndex: 1,
          onChanged: changes.add,
        ),
      ),
    );
    expect(tester.getSize(find.byType(MeoulSegmentTab)), const Size(353, 44));
    final note = find.bySemanticsLabel('쪽지 24, 새 알림');
    expect(
      tester.getSemantics(note),
      isSemantics(isSelected: false, hasTapAction: true),
    );
    await tester.tap(find.text('쪽지 24'));
    await tester.pumpAndSettle();
    expect(changes, [1]);
    expect(
      tester.getSemantics(find.bySemanticsLabel('노래 4')),
      isSemantics(isSelected: true),
    );
  });

  testWidgets('하단 탭은 안전 영역을 한 번만 적용하고 비활성 탭도 이름으로 선택할 수 있다', (tester) async {
    final changes = <int>[];
    for (final width in [393.0, 320.0, 270.0]) {
      await tester.pumpWidget(
        testApp(
          MediaQuery(
            data: const MediaQueryData(padding: EdgeInsets.only(bottom: 34)),
            child: MeoulBottomTabBar(
              items: tabs,
              selectedIndex: 1,
              onChanged: changes.add,
            ),
          ),
          width: width,
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byType(MeoulBottomTabBar)).height,
        56 + 2 + 34,
      );
      expect(find.byType(MeoulIcon), findsNWidgets(4));
      expect(find.text('설정'), findsNothing);
      expect(
        tester.getSemantics(find.bySemanticsLabel('보관함, 새 알림')),
        isSemantics(isSelected: true),
      );
      await tester.tap(find.bySemanticsLabel('설정'));
      await tester.pumpAndSettle();
    }
    expect(changes, [3, 3, 3]);
  });
}
