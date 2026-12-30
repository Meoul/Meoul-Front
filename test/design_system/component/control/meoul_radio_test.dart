import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/design_system/design_system.dart';

import '../../fixture.dart';

void main() {
  group('MeoulRadio', () {
    testWidgets('라디오의 터치 영역과 선택 상태는 독립적이며 부모가 상태를 갱신한다', (tester) async {
      var calls = 0;
      Widget radio(bool selected) => testApp(
        Center(
          child: MeoulRadio(
            selected: selected,
            label: '항목',
            onPressed: () => calls++,
          ),
        ),
      );
      await tester.pumpWidget(radio(false));
      final control = find.byType(MeoulRadio);
      expect(tester.getSize(control), const Size.square(44));
      await tester.tap(control);
      expect(calls, 1);

      await tester.pump();
      expect(
        tester.getSemantics(control),
        isSemantics(hasCheckedState: true, isChecked: false),
      );

      await tester.pumpWidget(radio(true));
      expect(
        tester.getSemantics(control),
        isSemantics(label: '항목', isChecked: true),
      );
    });
  });
}
