import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/design_system/design_system.dart';

import '../../fixture.dart';

void main() {
  group('MeoulTextField', () {
    testWidgets('입력 포커스, 한글과 이모지의 글자 수, 최대 길이, 지우기를 처리한다', (tester) async {
      final controller = TextEditingController();
      final focus = FocusNode();
      addTearDown(controller.dispose);
      addTearDown(focus.dispose);
      final changes = <String>[];
      await tester.pumpWidget(
        testApp(
          MeoulTextField(
            controller: controller,
            focusNode: focus,
            label: '닉네임',
            hintText: '닉네임을 입력해 주세요',
            helperText: '2자까지 입력할 수 있어요',
            maxLength: 2,
            onChanged: changes.add,
          ),
        ),
      );
      final field = find.byType(TextField);
      expect(tester.getSize(field).height, 56);
      expect(tester.getSize(find.byType(MeoulTextField)).height, 110);
      expect(find.text('0/2'), findsNothing);
      await tester.enterText(field, '봄🌈날');
      await tester.pumpAndSettle();
      expect(controller.text, '봄🌈');
      expect(find.text('2/2'), findsOneWidget);
      await tester.tap(find.byTooltip('입력 지우기'));
      await tester.pumpAndSettle();
      expect(controller.text, isEmpty);
      expect(changes, ['봄🌈', '']);
      expect(focus.hasFocus, isTrue);
      expect(find.text('0/2'), findsOneWidget);
      expect(find.byTooltip('입력 지우기'), findsNothing);
      focus.unfocus();
      await tester.pumpAndSettle();
      expect(find.text('0/2'), findsNothing);
    });

    for (final valid in [false, true]) {
      final result = valid ? '성공' : '오류';
      testWidgets('검증 결과가 $result 상태로 바뀌면 문구와 아이콘을 갱신한다', (tester) async {
        final controller = TextEditingController(text: '가은');
        addTearDown(controller.dispose);
        Widget field(bool success) => testApp(
          MeoulTextField(
            controller: controller,
            label: '닉네임',
            hintText: '입력',
            helperText: '안내',
            errorText: success ? null : '중복',
            successText: success ? '사용 가능' : null,
          ),
        );

        await tester.pumpWidget(field(!valid));
        await tester.pumpWidget(field(valid));
        await tester.pumpAndSettle();
        expect(find.text('안내'), findsNothing);
        expect(find.text(valid ? '사용 가능' : '중복'), findsOneWidget);
        final icon = tester.widget<MeoulIcon>(find.byType(MeoulIcon));
        expect(icon.icon, valid ? MeoulIcons.check : MeoulIcons.inputAlert);
      });
    }
  });
}
