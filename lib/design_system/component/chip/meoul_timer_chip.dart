import 'package:flutter/material.dart';
import 'package:meoul/design_system/component/chip/chip_value.dart';
import 'package:meoul/design_system/component/icon/meoul_icon.dart';
import 'package:meoul/design_system/component/icon/meoul_icons.dart';
import 'package:meoul/design_system/theme/extension/theme_context.dart';
import 'package:meoul/design_system/theme/token/layout_tokens.dart';
import 'package:meoul/design_system/theme/token/radius_tokens.dart';
import 'package:meoul/design_system/theme/token/spacing_tokens.dart';

/// 호출자가 남은 시간을 갱신한다. 상단 바에서는 칩 배치를 사용한다.
class MeoulTimerChip extends StatelessWidget {
  const MeoulTimerChip({super.key, required this.remaining});

  final Duration remaining;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final time = remaining.isNegative ? Duration.zero : remaining;
    final minutes = time.inMinutes;
    final seconds = time.inSeconds % Duration.secondsPerMinute;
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
              child: ChipValue(
                text: '$minutes:${seconds.toString().padLeft(2, '0')}',
                color: colors.timerChipForeground,
                minWidth: MeoulLayout.timerChipMinLabelWidth,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
