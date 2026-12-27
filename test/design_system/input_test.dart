import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/design_system/design_system.dart';

import 'fixture.dart';

void main() {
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

  testWidgets('화면의 검증 결과에 따라 안내 문구와 아이콘이 전환된다', (tester) async {
    final controller = TextEditingController(text: '가은');
    addTearDown(controller.dispose);
    for (final valid in [false, true]) {
      await tester.pumpWidget(
        testApp(
          MeoulTextField(
            controller: controller,
            label: '닉네임',
            hintText: '입력',
            helperText: '안내',
            errorText: valid ? null : '중복',
            successText: valid ? '사용 가능' : null,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('안내'), findsNothing);
      expect(find.text(valid ? '사용 가능' : '중복'), findsOneWidget);
      final icon = tester.widget<MeoulIcon>(find.byType(MeoulIcon));
      expect(icon.icon, valid ? MeoulIcons.check : MeoulIcons.inputAlert);
    }
  });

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

  testWidgets('검색어 변경, 검색 제출, 외부 컨트롤러 변경과 지우기를 구분한다', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    final changes = <String>[];
    final submissions = <String>[];
    await tester.pumpWidget(
      testApp(
        MeoulSearchField(
          controller: controller,
          hintText: '장소 검색',
          onChanged: changes.add,
          onSubmitted: submissions.add,
        ),
      ),
    );
    final field = find.byType(TextField);
    expect(tester.getSize(field).height, 56);
    await tester.enterText(field, '뚝섬');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(submissions, ['뚝섬']);
    controller.clear();
    await tester.pump();
    expect(find.byTooltip('입력 지우기'), findsNothing);
    controller.text = '한강';
    await tester.pump();
    await tester.tap(find.byTooltip('입력 지우기'));
    await tester.pumpAndSettle();
    expect(changes, ['뚝섬', '']);
    expect(controller.text, isEmpty);
  });
}
