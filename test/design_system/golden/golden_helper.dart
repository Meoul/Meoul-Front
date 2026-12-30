import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/design_system/design_system.dart';

const _boundary = Key('golden');
const _baseline = bool.fromEnvironment('MEOUL_GOLDEN_BASELINE');
const _preview = bool.fromEnvironment('MEOUL_GOLDEN_PREVIEW');
const _width = 393.0;

String? _goldenDirectory() {
  if (_baseline) {
    if (_preview) {
      throw ArgumentError('기준 이미지와 미리보기 모드는 함께 사용할 수 없습니다.');
    }
    if (!Platform.isLinux) {
      throw UnsupportedError('기준 이미지 생성과 비교는 Linux에서만 지원합니다.');
    }
    return 'goldens';
  }

  // 기본 CI도 Linux에서 실행하므로 기준 이미지 비교는 명시적으로 요청할 때만 한다.
  if (_preview || autoUpdateGoldenFiles) return '../../build/golden_preview';
  return null;
}

class GoldenSample {
  const GoldenSample(
    this.name,
    this.build, {
    this.surfaceHeight = 1080,
    this.beforePump,
    this.afterPump,
  });

  final String name;
  final Widget Function() build;
  final double surfaceHeight;
  final Future<void> Function(WidgetTester)? beforePump;
  final FutureOr<void> Function(WidgetTester)? afterPump;
}

void testGoldenSample(GoldenSample sample, Brightness brightness) {
  final name = '${sample.name}_${brightness.name}';
  final directory = _goldenDirectory();
  testWidgets('${directory == null ? '렌더링' : '골든'} · $name', (tester) async {
    await tester.binding.setSurfaceSize(Size(_width, sample.surfaceHeight));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final disableShadows = debugDisableShadows;
    debugDisableShadows = false;
    try {
      await sample.beforePump?.call(tester);
      await tester.pumpWidget(_frame(brightness, sample.build()));
      await tester.pumpAndSettle();
      await sample.afterPump?.call(tester);
      expect(tester.takeException(), isNull);

      if (directory == null) return;
      await expectLater(
        find.byKey(_boundary),
        matchesGoldenFile('$directory/$name.png'),
      );
    } finally {
      debugDisableShadows = disableShadows;
    }
  });
}

Widget _frame(Brightness brightness, Widget child) {
  final theme = brightness == Brightness.light
      ? MeoulTheme.light
      : MeoulTheme.dark;
  return MaterialApp(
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
              child: SizedBox(width: _width, child: child),
            ),
          ),
        ),
      ),
    ),
  );
}

Future<void> loadGoldenAssets() async {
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

Widget sampleColumn(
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

void expectHorizontalInset(WidgetTester tester, Finder finder, double inset) {
  expect(finder, findsWidgets);
  final bounds = tester.getRect(find.byKey(_boundary));
  for (final box in tester.renderObjectList<RenderBox>(finder)) {
    final left = box.localToGlobal(Offset.zero).dx;
    expect(left - bounds.left, inset);
    expect(bounds.right - left - box.size.width, inset);
  }
}
