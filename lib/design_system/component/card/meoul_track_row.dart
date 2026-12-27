import 'package:flutter/material.dart';
import 'package:meoul/design_system/component/control/meoul_radio.dart';
import 'package:meoul/design_system/component/icon/meoul_icon.dart';
import 'package:meoul/design_system/component/icon/meoul_icons.dart';
import 'package:meoul/design_system/theme/extension/theme_context.dart';
import 'package:meoul/design_system/theme/token/color_tokens.dart';
import 'package:meoul/design_system/theme/token/layout_tokens.dart';
import 'package:meoul/design_system/theme/token/radius_tokens.dart';
import 'package:meoul/design_system/theme/token/spacing_tokens.dart';
import 'package:meoul/design_system/theme/token/typography_tokens.dart';

/// rank를 생략하면 보관함 아이콘을 표시한다. 선택 상태는 부모가 관리한다.
class MeoulTrackRow extends StatelessWidget {
  const MeoulTrackRow({
    super.key,
    required this.cover,
    required this.title,
    required this.artist,
    required this.selected,
    required this.onTap,
    this.rank,
  }) : assert(rank == null || rank > 0);

  final Widget cover;
  final String title;
  final String artist;
  final bool selected;
  final VoidCallback? onTap;
  final int? rank;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      container: true,
      checked: selected,
      inMutuallyExclusiveGroup: true,
      enabled: onTap != null,
      child: Material(
        color: selected ? colors.borderSubtle : Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(
              minHeight: MeoulLayout.trackRowHeight,
            ),
            padding: const EdgeInsets.fromLTRB(
              14,
              MeoulSpacing.space12,
              MeoulSpacing.space16,
              MeoulSpacing.space12,
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 28,
                  child: Center(
                    heightFactor: 1,
                    child: rank == null
                        ? MeoulIcon(
                            MeoulIcons.pocket,
                            size: 20,
                            color: selected
                                ? colors.brandPrimary
                                : ColorTokens.neutral500,
                            semanticsLabel: '보관함',
                          )
                        : FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              '$rank',
                              style: MeoulTypography.subtitle.copyWith(
                                color: ColorTokens.neutral500,
                              ),
                            ),
                          ),
                  ),
                ),
                const SizedBox(width: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(MeoulRadius.sm),
                  child: SizedBox.square(
                    dimension: MeoulLayout.albumCoverSize,
                    child: cover,
                  ),
                ),
                const SizedBox(width: MeoulSpacing.space12),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: MeoulSpacing.space2,
                    children: [
                      Text(
                        title,
                        style: MeoulTypography.bodyMedium.copyWith(
                          color: colors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        artist,
                        style: MeoulTypography.microMedium.copyWith(
                          color: ColorTokens.neutral500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: MeoulSpacing.space12),
                RadioIndicator(selected: selected),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
