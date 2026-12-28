import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/design_system/design_system.dart';

import 'fixture.dart';

const _boundary = Key('golden');
const _preview = bool.fromEnvironment('MEOUL_GOLDEN_PREVIEW');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final samples = {
    'icons': _icons,
    'buttons': _buttons,
    'inputs': _inputs,
    'controls': _controls,
    'tracks': _tracks,
    'tabs': _tabs,
    'nav_bar': _navBar,
    'chips': _chips,
  };

  setUpAll(_loadAssets);
  for (final brightness in Brightness.values) {
    for (final sample in samples.entries) {
      final name = '${sample.key}_${brightness.name}';
      final compare = Platform.isMacOS || _preview || autoUpdateGoldenFiles;
      testWidgets('${compare ? '골든' : '렌더링'} · $name', (tester) async {
        await tester.binding.setSurfaceSize(
          Size(393, sample.key == 'inputs' ? 1280 : 1080),
        );
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final theme = brightness == Brightness.light
            ? MeoulTheme.light
            : MeoulTheme.dark;
        final disableShadows = debugDisableShadows;
        debugDisableShadows = false;
        try {
          if (sample.key == 'chips') {
            await tester.pumpWidget(const SizedBox.shrink());
            final context = tester.element(find.byType(SizedBox));
            await tester.runAsync(
              () => precacheImage(
                const AssetImage('assets/images/meoul_candy_ice.png'),
                context,
              ),
            );
          }
          await tester.pumpWidget(
            MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: theme.copyWith(platform: TargetPlatform.iOS),
              home: Scaffold(
                body: Align(
                  alignment: Alignment.topCenter,
                  child: RepaintBoundary(
                    key: _boundary,
                    child: ColoredBox(
                      color: theme.colorScheme.surface,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: SizedBox(width: 393, child: sample.value()),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          if (sample.key == 'chips') {
            final chips = find.byType(MeoulCandyChip);
            expect(chips, findsWidgets);
            final images = find.descendant(
              of: chips,
              matching: find.byType(RawImage),
            );
            expect(images, findsNWidgets(chips.evaluate().length));
            for (final image in tester.widgetList<RawImage>(images)) {
              expect(image.image, isNotNull);
            }
          }
          if (sample.key == 'buttons') {
            _expectHorizontalInset(
              tester,
              find.widgetWithText(MeoulButton, '다음'),
              24,
            );
            for (final label in tester.renderObjectList<RenderParagraph>(
              find.text('미리보기'),
            )) {
              expect(label.didExceedMaxLines, isFalse);
            }
          }
          if (sample.key == 'inputs') {
            _expectHorizontalInset(tester, find.byType(MeoulTextField), 24);
            _expectHorizontalInset(tester, find.byType(MeoulSelectField), 24);
            _expectHorizontalInset(tester, find.byType(MeoulSearchField), 20);
            await tester.showKeyboard(find.byType(TextField).at(1));
            await tester.pump();
            // 커서가 처음 깜빡이기 전, 포커스 테두리 애니메이션이 끝난 시점에 캡처한다.
            await tester.pump(const Duration(milliseconds: 250));
            expect(find.text('2/10'), findsOneWidget);
          }
          expect(tester.takeException(), isNull);
          if (compare) {
            // macOS 외에는 --update-goldens로도 저장소의 기준 이미지를 바꾸지 않는다.
            final directory = Platform.isMacOS
                ? 'goldens'
                : '../../build/golden_preview';
            await expectLater(
              find.byKey(_boundary),
              matchesGoldenFile('$directory/$name.png'),
            );
          }
        } finally {
          debugDisableShadows = disableShadows;
        }
      });
    }
  }
}

void _expectHorizontalInset(WidgetTester tester, Finder finder, double inset) {
  expect(finder, findsWidgets);
  final bounds = tester.getRect(find.byKey(_boundary));
  for (final box in tester.renderObjectList<RenderBox>(finder)) {
    final left = box.localToGlobal(Offset.zero).dx;
    expect(left - bounds.left, inset);
    expect(bounds.right - left - box.size.width, inset);
  }
}

Future<void> _loadAssets() async {
  for (final asset in ['meoul_symbol', 'meoul_wordmark']) {
    await SvgAssetLoader('assets/images/$asset.svg').loadBytes(null);
  }
  for (final family in [
    MeoulTypography.baseFamily,
    MeoulTypography.numericFamily,
  ]) {
    final loader = FontLoader(family)
      ..addFont(rootBundle.load('assets/fonts/${family}Variable.ttf'));
    await loader.load();
  }
  for (final icon in MeoulIcons.values) {
    final paths = [
      if (icon.assetPath != null) icon.assetPath!,
      for (final layer in icon.layers) 'assets/icons/${layer.asset}.svg',
    ];
    for (final path in paths) {
      await SvgAssetLoader(path).loadBytes(null);
    }
  }
}

Widget _icons() {
  return Wrap(
    alignment: WrapAlignment.center,
    children: [
      for (final icon in MeoulIcons.values)
        SizedBox.square(dimension: 52, child: Center(child: MeoulIcon(icon))),
    ],
  );
}

Widget _inset(
  List<Widget> children, {
  double spacing = 16,
  double horizontal = MeoulLayout.screenPadding,
}) {
  return Padding(
    padding: EdgeInsets.symmetric(horizontal: horizontal),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: spacing,
      children: children,
    ),
  );
}

Widget _buttons() {
  return _inset([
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
    _inset(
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

TextEditingController _controller([String text = '']) {
  final controller = TextEditingController(text: text);
  addTearDown(controller.dispose);
  return controller;
}

Widget _inputs() {
  const songHint = '노래나 아티스트 검색';
  const placeHint = '장소 이름으로 찾기';
  final fields = _inset([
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
  final searchFields = _inset([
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

Widget _optionChips({required bool glass}) {
  return Row(
    spacing: 7,
    children: [
      for (final (icon, label, value, highlight) in const [
        (MeoulIcons.optionText, '글씨', '손글씨', true),
        (MeoulIcons.optionSpark, '효과', '반딧불', true),
        (MeoulIcons.optionVinyl, '레코드판', '기본', false),
      ])
        Expanded(
          child: glass
              ? MeoulOptionChip.glass(
                  icon: icon,
                  label: label,
                  value: value,
                  highlightIcon: highlight,
                  onPressed: noop,
                )
              : MeoulOptionChip(
                  icon: icon,
                  label: label,
                  value: value,
                  onPressed: noop,
                ),
        ),
    ],
  );
}

Widget _controls() {
  return Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      _inset([_optionChips(glass: false)]),
      Builder(
        builder: (context) => ColoredBox(
          color: context.colors.brandBlack,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: _optionChips(glass: true),
          ),
        ),
      ),
      _inset([
        const Row(
          children: [
            MeoulRadio(selected: true, label: '선택', onPressed: noop),
            MeoulRadio(selected: false, label: '미선택', onPressed: noop),
            MeoulBadge(),
          ],
        ),
        const MeoulDatePlace(date: '2026. 9. 18', place: '성수역 3번 출구'),
        const MeoulDatePlace(date: '2026. 9. 29', place: '뚝섬한강공원'),
      ]),
    ],
  );
}

Widget _tracks() {
  const cover = DecoratedBox(
    decoration: BoxDecoration(gradient: MeoulGradients.emphasis),
  );
  Widget track(
    MeoulTrackRowVariant variant, {
    int? rank,
    bool selected = false,
    bool highlighted = false,
    String title = 'seasons',
    String artist = 'wave to earth',
  }) => MeoulTrackRow(
    variant: variant,
    title: title,
    artist: artist,
    cover: cover,
    selected: selected,
    highlighted: highlighted,
    rank: rank,
    onTap: noop,
  );

  const plain = MeoulTrackRowVariant.plain;
  const outlined = MeoulTrackRowVariant.outlined;
  const compact = MeoulTrackRowVariant.compact;
  return Column(
    mainAxisSize: MainAxisSize.min,
    spacing: MeoulSpacing.space16,
    children: [
      _inset([
        track(outlined, selected: true),
        track(outlined, title: '멈춰있을게 (Picture)', artist: 'homezone'),
        track(outlined, rank: 1, title: 'love.'),
      ], spacing: MeoulLayout.trackRowGap),
      Column(
        mainAxisSize: MainAxisSize.min,
        spacing: MeoulLayout.trackRowGap,
        children: [
          track(plain, selected: true),
          track(plain, title: '멈춰있을게 (Picture)', artist: 'homezone'),
          track(plain, rank: 1, selected: true, title: 'love.'),
          track(plain, rank: 12, title: '이름이 긴 노래의 제목과 부가 설명을 한 줄로 표시'),
        ],
      ),
      _inset([
        track(compact, selected: true),
        track(compact, title: '멈춰있을게 (Picture)', artist: 'homezone'),
        track(compact, rank: 1, title: 'love.'),
      ], spacing: MeoulLayout.compactTrackRowGap),
      _inset([
        track(compact, rank: 1, highlighted: true, title: 'love.'),
        track(compact, rank: 2, title: 'Square', artist: '백예린'),
      ], spacing: MeoulLayout.compactTrackRowGap),
    ],
  );
}

Widget _tabs() {
  final tabs = bottomTabs();
  return Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      _inset([
        MeoulSegmentTab.compact(
          labels: const ['노래 0', '쪽지 0'],
          selectedIndex: 0,
          onChanged: (_) {},
        ),
        for (final (index, flat) in [(0, false), (1, false), (1, true)])
          MeoulSegmentTab(
            labels: const ['노래 4', '쪽지 24'],
            selectedIndex: index,
            badgeIndex: 1,
            badgeCount: 1,
            flat: flat,
            onChanged: (_) {},
          ),
      ]),
      for (var index = 0; index < tabs.length; index++)
        MeoulBottomTabBar(items: tabs, selectedIndex: index, onChanged: (_) {}),
      for (final index in [1, 3])
        MeoulBottomTabBar(
          items: bottomTabs(badgeCount: 1),
          selectedIndex: index,
          variant: MeoulTabBarVariant.tinted,
          onChanged: (_) {},
        ),
      MeoulBottomTabBar(
        items: tabs,
        selectedIndex: 0,
        variant: MeoulTabBarVariant.solid,
        onChanged: (_) {},
      ),
    ],
  );
}

Widget _navBar() {
  return const Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      MeoulNavBar(title: '남길 노래 고르기', onLeadingPressed: noop),
      MeoulNavBar(title: '보관함'),
      MeoulNavBar(onLeadingPressed: noop),
      MeoulNavBar.wordmark(onLeadingPressed: noop),
      MeoulNavBar.wordmark(
        leadingIcon: MeoulIcons.close,
        onLeadingPressed: noop,
      ),
      MeoulNavBar.wordmark(),
    ],
  );
}

Widget _chips() {
  return Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      const MeoulNavBar(
        title: '교환할 노래 고르기',
        onLeadingPressed: noop,
        trailing: MeoulTimerChip(remaining: Duration(minutes: 4, seconds: 41)),
        trailingPlacement: MeoulNavBarTrailingPlacement.chip,
      ),
      const MeoulNavBar(
        onLeadingPressed: noop,
        trailing: MeoulCandyChip(count: 10, onCharge: noop),
      ),
      const MeoulNavBar(
        title: 'call this love',
        onLeadingPressed: noop,
        trailing: MeoulCandyChip(count: 10, onCharge: noop),
      ),
      const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 12,
        children: [
          MeoulTimerChip(remaining: Duration.zero),
          MeoulTimerChip(remaining: Duration(minutes: 12, seconds: 3)),
          MeoulCandyChip(count: 0, onCharge: noop),
          MeoulCandyChip(count: 12345, onCharge: noop),
        ],
      ),
      const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 12,
        children: [
          MeoulCandyChip.balance(count: 10, onCharge: noop),
          MeoulCandyChip.balance(count: 10),
          MeoulCandyChip.balance(count: 0),
          MeoulCandyChip.balance(count: 12345, onCharge: noop),
        ],
      ),
      Builder(
        builder: (context) => ColoredBox(
          color: context.colors.brandBlack,
          child: const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 12,
              children: [
                MeoulCandyChip.balance(count: 10, onCharge: noop, glass: true),
                MeoulCandyChip.balance(
                  count: 12345,
                  onCharge: noop,
                  glass: true,
                ),
              ],
            ),
          ),
        ),
      ),
    ],
  );
}
