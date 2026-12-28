import 'package:flutter/material.dart';
import 'package:meoul/design_system/component/chip/chip_value.dart';
import 'package:meoul/design_system/component/icon/meoul_icon.dart';
import 'package:meoul/design_system/component/icon/meoul_icons.dart';
import 'package:meoul/design_system/theme/extension/theme_context.dart';
import 'package:meoul/design_system/theme/token/layout_tokens.dart';
import 'package:meoul/design_system/theme/token/radius_tokens.dart';
import 'package:meoul/design_system/theme/token/spacing_tokens.dart';
import 'package:meoul/design_system/theme/token/typography_tokens.dart';

class MeoulTimerChip extends StatelessWidget {
  static final _timeStyle = MeoulTypography.microMedium.copyWith(
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  const MeoulTimerChip({super.key, required this.remaining});

  final Duration remaining;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final time = remaining.isNegative ? Duration.zero : remaining;
    final minutes = time.inMinutes;
    final seconds = time.inSeconds % Duration.secondsPerMinute;
    final fontSize = _timeStyle.fontSize!;
    final enlarged =
        MediaQuery.textScalerOf(context).scale(fontSize) > fontSize;
    const labelWidth = MeoulLayout.timerChipMinLabelWidth;
    return Semantics(
      container: true,
      excludeSemantics: true,
      label: '남은 시간',
      value: '$minutes분 $seconds초',
      child: Container(
        height: MeoulLayout.timerChipHeight,
        padding: const EdgeInsets.symmetric(horizontal: MeoulSpacing.space12),
        decoration: BoxDecoration(
          color: colors.brandSecondarySubtle,
          borderRadius: BorderRadius.circular(MeoulRadius.full),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: MeoulLayout.timerChipGap,
          children: [
            MeoulIcon(
              MeoulIcons.clock,
              size: MeoulLayout.timerChipIconSize,
              color: colors.timerChipForeground,
            ),
            Flexible(
              child: SizedBox(
                width: minutes < 10 && !enlarged ? labelWidth : null,
                child: ChipValue(
                  text: '$minutes:${seconds.toString().padLeft(2, '0')}',
                  color: colors.timerChipForeground,
                  minWidth: labelWidth,
                  style: _timeStyle,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
