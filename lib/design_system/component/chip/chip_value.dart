import 'package:flutter/material.dart';
import 'package:meoul/design_system/theme/token/typography_tokens.dart';

/// 상단 바가 좁아져도 남은 시간과 잔액의 마지막 자리까지 보이게 한다.
class ChipValue extends StatelessWidget {
  const ChipValue({
    super.key,
    required this.text,
    required this.color,
    required this.minWidth,
    this.style = MeoulTypography.microMedium,
  });

  final String text;
  final Color color;
  final double minWidth;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(minWidth: minWidth),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          text,
          maxLines: 1,
          softWrap: false,
          style: style.copyWith(color: color),
        ),
      ),
    );
  }
}
