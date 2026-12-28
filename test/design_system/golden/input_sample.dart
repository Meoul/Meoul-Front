import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/design_system/design_system.dart';

import '../fixture.dart';
import 'golden_helper.dart';

const inputSample = GoldenSample(
  'inputs',
  _inputs,
  surfaceHeight: 1280,
  afterPump: _checkFieldsAndFocus,
);

Future<void> _checkFieldsAndFocus(WidgetTester tester) async {
  expectHorizontalInset(tester, find.byType(MeoulTextField), 24);
  expectHorizontalInset(tester, find.byType(MeoulSelectField), 24);
  expectHorizontalInset(tester, find.byType(MeoulSearchField), 20);
  await tester.showKeyboard(find.byType(TextField).at(1));
  await tester.pump();
  // 커서가 처음 깜빡이기 전, 포커스 테두리 애니메이션이 끝난 시점에 캡처한다.
  await tester.pump(const Duration(milliseconds: 250));
  expect(find.text('2/10'), findsOneWidget);
}

TextEditingController _controller([String text = '']) {
  final controller = TextEditingController(text: text);
  addTearDown(controller.dispose);
  return controller;
}

Widget _inputs() {
  const songHint = '노래나 아티스트 검색';
  const placeHint = '장소 이름으로 찾기';
  final fields = sampleColumn([
    for (var i = 0; i < 4; i++)
      MeoulTextField(
        controller: _controller(['', '가은', '가은', '가'][i]),
        label: '닉네임',
        hintText: '닉네임을 입력해 주세요',
        helperText: '2~10자 · 한글, 영문, 숫자만 쓸 수 있어요',
        maxLength: 10,
        successText: i == 2 ? '사용할 수 있는 닉네임이에요' : null,
        errorText: i == 3 ? '2자 이상 작성해주세요' : null,
      ),
    for (var i = 0; i < 3; i++)
      MeoulSelectField(
        label: '태어난 해',
        hintText: '태어난 해를 선택해 주세요',
        value: i == 0 ? null : '2001년',
        showCheck: i == 2,
        onTap: noop,
      ),
  ], horizontal: MeoulSpacing.space24);
  final searchFields = sampleColumn([
    MeoulSearchField(controller: _controller(), hintText: songHint),
    MeoulSearchField(
      controller: _controller(),
      hintText: songHint,
      variant: MeoulSearchFieldVariant.outlined,
    ),
    MeoulSearchField(
      controller: _controller('뚝섬'),
      hintText: placeHint,
      variant: MeoulSearchFieldVariant.outlined,
    ),
  ]);
  final floating = MeoulSearchField(
    controller: _controller(),
    hintText: placeHint,
    variant: MeoulSearchFieldVariant.floating,
  );
  const padding = EdgeInsets.symmetric(horizontal: 20, vertical: 12);
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: [
      fields,
      searchFields,
      ColoredBox(
        color: MeoulTheme.dark.colorScheme.surface,
        child: Padding(
          padding: padding,
          child: MeoulSearchField(
            controller: _controller('뚝섬'),
            hintText: placeHint,
            variant: MeoulSearchFieldVariant.glass,
          ),
        ),
      ),
      Builder(
        builder: (context) => ColoredBox(
          color: context.colors.mapGround,
          child: Padding(padding: padding, child: floating),
        ),
      ),
    ],
  );
}
