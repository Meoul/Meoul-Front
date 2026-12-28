import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/design_system/design_system.dart';

import '../fixture.dart';
import 'golden_helper.dart';

const chipSample = GoldenSample(
  'chips',
  _chips,
  beforePump: _precacheCandyImage,
  afterPump: _checkCandyImages,
);

Future<void> _precacheCandyImage(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  final context = tester.element(find.byType(SizedBox));
  await tester.runAsync(
    () => precacheImage(
      const AssetImage('assets/images/meoul_candy_ice.png'),
      context,
    ),
  );
}

void _checkCandyImages(WidgetTester tester) {
  final chips = find.byType(MeoulCandyChip);
  expect(chips, findsWidgets);
  final images = find.descendant(of: chips, matching: find.byType(RawImage));
  expect(images, findsNWidgets(chips.evaluate().length));
  for (final image in tester.widgetList<RawImage>(images)) {
    expect(image.image, isNotNull);
  }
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
