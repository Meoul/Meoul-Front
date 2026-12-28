import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/design_system/design_system.dart';

import '../fixture.dart';
import 'golden_helper.dart';

const buttonSample = GoldenSample(
  'buttons',
  _buttons,
  afterPump: _checkButtons,
);

void _checkButtons(WidgetTester tester) {
  expectHorizontalInset(tester, find.widgetWithText(MeoulButton, '다음'), 24);
  for (final label in tester.renderObjectList<RenderParagraph>(
    find.text('미리보기'),
  )) {
    expect(label.didExceedMaxLines, isFalse);
  }
}

Widget _buttons() {
  return sampleColumn([
    for (final variant in const [
      MeoulButtonVariant.primary,
      MeoulButtonVariant.secondary,
      MeoulButtonVariant.ghost,
    ])
      for (final disabled in [false, true])
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final size in const [
              MeoulButtonSize.large,
              MeoulButtonSize.medium,
              MeoulButtonSize.small,
            ])
              MeoulButton(
                label: '가져가기',
                onPressed: disabled ? null : noop,
                variant: variant,
                size: size,
              ),
          ],
        ),
    sampleColumn(
      const [
        MeoulButton.step(label: '다음', onPressed: noop),
        MeoulButton.step(label: '다음', onPressed: null),
      ],
      spacing: 12,
      horizontal: MeoulSpacing.space24 - MeoulLayout.screenPadding,
    ),
    const Row(
      spacing: 8,
      children: [
        SizedBox(
          width: 108,
          child: MeoulButton(
            label: '미리보기',
            variant: MeoulButtonVariant.outlined,
            onPressed: noop,
          ),
        ),
        Expanded(
          child: MeoulButton(label: '여기에 남기기', onPressed: noop),
        ),
      ],
    ),
    const Row(
      children: [
        MeoulIconButton(icon: MeoulIcons.home, label: '홈', onPressed: noop),
        MeoulIconButton(icon: MeoulIcons.more, label: '더보기', onPressed: noop),
        MeoulIconButton(icon: MeoulIcons.home, label: '홈', onPressed: null),
      ],
    ),
    const DecoratedBox(
      decoration: BoxDecoration(gradient: MeoulGradients.sunsetSky),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                MeoulIconButton.glass(
                  icon: MeoulIcons.close,
                  label: '닫기',
                  onPressed: noop,
                ),
                MeoulIconButton.glass(
                  icon: MeoulIcons.share,
                  label: '공유',
                  onPressed: noop,
                ),
              ],
            ),
            MeoulButton(
              label: '시작하기',
              variant: MeoulButtonVariant.clear,
              onPressed: noop,
            ),
            MeoulButton(
              label: '시작하기',
              variant: MeoulButtonVariant.glass,
              onPressed: noop,
            ),
            Row(
              spacing: 8,
              children: [
                SizedBox(
                  width: 108,
                  child: MeoulButton(
                    label: '미리보기',
                    variant: MeoulButtonVariant.glassOutlined,
                    onPressed: noop,
                  ),
                ),
                Expanded(
                  child: MeoulButton(
                    label: '여기에 남기기',
                    variant: MeoulButtonVariant.glassStrong,
                    size: MeoulButtonSize.sheet,
                    onPressed: noop,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
    const MeoulButton(
      label: '이 노래 가져가기',
      variant: MeoulButtonVariant.emphasis,
      onPressed: noop,
    ),
  ], spacing: 12);
}
