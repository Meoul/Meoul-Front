import 'package:flutter/material.dart';
import 'package:meoul/design_system/design_system.dart';

import '../fixture.dart';
import 'golden_helper.dart';

const controlSample = GoldenSample('controls', _controls);

Widget _controls() {
  return Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      sampleColumn([_optionChips(glass: false)]),
      Builder(
        builder: (context) => ColoredBox(
          color: context.colors.brandBlack,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: _optionChips(glass: true),
          ),
        ),
      ),
      sampleColumn([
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
