import 'package:flutter/material.dart';
import 'package:meoul/design_system/design_system.dart';

import 'golden_helper.dart';

const iconSample = GoldenSample('icons', _icons);

Widget _icons() {
  return Wrap(
    alignment: WrapAlignment.center,
    children: [
      for (final icon in MeoulIcons.values)
        SizedBox.square(dimension: 52, child: Center(child: MeoulIcon(icon))),
    ],
  );
}
