import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/design_system/design_system.dart';

import '../../fixture.dart';

void main() {
  group('MeoulSelectField', () {
    testWidgets('선택창은 직접 입력 없이 선택 요청을 전달하고 선택 결과를 표시한다', (tester) async {
      var taps = 0;
      Widget select(String? value) => testApp(
        MeoulSelectField(
          label: '태어난 해',
          hintText: '선택해 주세요',
          value: value,
          showCheck: true,
          onTap: () => taps++,
        ),
      );
      await tester.pumpWidget(select(null));
      expect(find.byType(EditableText), findsNothing);
      expect(tester.getSize(find.byType(MeoulSelectField)).height, 86);
      await tester.tap(find.text('선택해 주세요'));
      expect(taps, 1);
      await tester.pumpWidget(select('2001년'));
      expect(find.text('2001년'), findsOneWidget);
      expect(
        tester.widget<MeoulIcon>(find.byType(MeoulIcon)).icon,
        MeoulIcons.check,
      );
    });
  });
}
