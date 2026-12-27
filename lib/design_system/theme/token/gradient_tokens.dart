import 'package:flutter/painting.dart';
import 'package:meoul/design_system/theme/token/color_tokens.dart';

abstract final class MeoulGradients {
  static const emphasis = LinearGradient(
    colors: [ColorTokens.main300, Color(0xFF_FFB468)],
  );
}
