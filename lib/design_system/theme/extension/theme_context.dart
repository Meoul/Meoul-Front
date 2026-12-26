import 'package:flutter/material.dart';
import 'package:meoul/design_system/theme/extension/meoul_colors.dart';

extension MeoulThemeContext on BuildContext {
  MeoulColors get colors => Theme.of(this).extension<MeoulColors>()!;
}
