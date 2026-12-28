import 'package:flutter/material.dart';
import 'package:meoul/design_system/component/control/meoul_radio.dart';
import 'package:meoul/design_system/component/icon/meoul_icon.dart';
import 'package:meoul/design_system/component/icon/meoul_icons.dart';
import 'package:meoul/design_system/theme/extension/theme_context.dart';
import 'package:meoul/design_system/theme/token/layout_tokens.dart';
import 'package:meoul/design_system/theme/token/radius_tokens.dart';
import 'package:meoul/design_system/theme/token/spacing_tokens.dart';
import 'package:meoul/design_system/theme/token/typography_tokens.dart';

enum MeoulTrackRowVariant { plain, outlined, compact }

class MeoulTrackRow extends StatelessWidget {
  const MeoulTrackRow({
    super.key,
    required this.cover,
    required this.title,
    required this.artist,
    required this.selected,
    required this.onTap,
    this.rank,
    this.variant = MeoulTrackRowVariant.plain,
    this.highlighted = false,
  }) : assert(rank == null || rank > 0);

  final Widget cover;
  final String title;
  final String artist;
  final bool selected;
  final VoidCallback? onTap;

  /// 순위가 없으면 보관함 곡으로 표시한다.
  final int? rank;
  final MeoulTrackRowVariant variant;

  /// 선택 상태를 바꾸지 않고 미선택 곡의 배경만 강조한다.
  final bool highlighted;

  bool get _compact => variant == MeoulTrackRowVariant.compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (height, radius, side) = switch (variant) {
      MeoulTrackRowVariant.compact => (
        MeoulLayout.compactTrackRowHeight,
        MeoulRadius.compactTrackRow,
        BorderSide.none,
      ),
      MeoulTrackRowVariant.outlined when selected => (
        MeoulLayout.outlinedTrackRowHeight,
        MeoulRadius.md,
        BorderSide(color: colors.trackRowSelectedBorder),
      ),
      _ => (
        MeoulLayout.trackRowHeight,
        selected ? MeoulRadius.none : MeoulRadius.xl,
        BorderSide.none,
      ),
    };
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: side,
    );
    final background = switch ((selected, highlighted)) {
      (true, _) => colors.trackRowSelectedBackground,
      (false, true) => colors.trackRowHighlight,
      (false, false) => Colors.transparent,
    };
    final padding = _compact
        ? EdgeInsets.fromLTRB(
            rank == null ? MeoulSpacing.space8 : MeoulSpacing.space4,
            MeoulSpacing.space8,
            MeoulLayout.compactTrackRowEndPadding,
            MeoulSpacing.space8,
          )
        : const EdgeInsets.fromLTRB(
            MeoulLayout.trackRowLeadingGap,
            MeoulSpacing.space12,
            MeoulSpacing.space16,
            MeoulSpacing.space12,
          );

    return Semantics(
      container: true,
      checked: selected,
      inMutuallyExclusiveGroup: true,
      enabled: onTap != null,
      child: Material(
        shape: shape,
        color: background,
        child: InkWell(
          customBorder: shape,
          onTap: onTap,
          child: Container(
            constraints: BoxConstraints(minHeight: height),
            padding: padding.add(shape.dimensions),
            child: Row(
              children: [
                if (!_compact || rank != null) ...[
                  _leading(context),
                  SizedBox(
                    width: _compact
                        ? MeoulSpacing.space12
                        : MeoulLayout.trackRowLeadingGap,
                  ),
                ],
                ClipRRect(
                  borderRadius: BorderRadius.circular(MeoulRadius.sm),
                  child: SizedBox.square(
                    dimension: _compact
                        ? MeoulLayout.compactAlbumCoverSize
                        : MeoulLayout.albumCoverSize,
                    child: cover,
                  ),
                ),
                const SizedBox(width: MeoulSpacing.space12),
                Expanded(child: _details(context)),
                const SizedBox(width: MeoulSpacing.space12),
                RadioIndicator(selected: selected, flat: _compact),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _leading(BuildContext context) {
    final colors = context.colors;
    final pocketColor = switch (variant) {
      _ when !selected => colors.contentMuted,
      MeoulTrackRowVariant.outlined => colors.brandPrimary,
      _ => colors.brandBlack,
    };
    final rankStyle = _compact
        ? MeoulTypography.numericSmall
        : MeoulTypography.subtitle;
    return SizedBox(
      width: _compact
          ? MeoulLayout.compactTrackRankWidth
          : MeoulLayout.trackRowLeadingWidth,
      child: Center(
        heightFactor: 1,
        child: rank == null
            ? MeoulIcon(
                MeoulIcons.trackPocket,
                color: pocketColor,
                semanticsLabel: '보관함',
              )
            : FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '$rank',
                  style: rankStyle.copyWith(color: colors.contentMuted),
                ),
              ),
      ),
    );
  }

  Widget _details(BuildContext context) {
    final colors = context.colors;
    final onLight = selected || highlighted;
    final artistColor = switch (variant) {
      MeoulTrackRowVariant.compact =>
        onLight ? colors.textSecondaryOnLight : colors.textSecondary,
      _ => colors.contentMuted,
    };
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: MeoulSpacing.space2,
      children: [
        Text(
          title,
          style: MeoulTypography.bodyMedium.copyWith(
            color: onLight ? colors.brandBlack : colors.textPrimary,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        Text(
          artist,
          style: MeoulTypography.microMedium.copyWith(color: artistColor),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
