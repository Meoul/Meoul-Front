import 'package:flutter/material.dart';
import 'package:meoul/design_system/theme/extension/theme_context.dart';
import 'package:meoul/design_system/theme/token/color_tokens.dart';
import 'package:meoul/design_system/theme/token/effect_tokens.dart';
import 'package:meoul/design_system/theme/token/radius_tokens.dart';
import 'package:meoul/design_system/theme/token/spacing_tokens.dart';
import 'package:meoul/design_system/theme/token/typography_tokens.dart';

class MeoulSelectedTrackCard extends StatelessWidget {
  const MeoulSelectedTrackCard({
    super.key,
    required this.cover,
    required this.label,
    required this.title,
    required this.artist,
  });

  final Widget cover;
  final String label;
  final String title;
  final String artist;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.brandBlack,
        borderRadius: BorderRadius.circular(MeoulRadius.lg),
        boxShadow: MeoulEffects.elevationLg,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: MeoulSpacing.space12,
        ),
        child: Row(
          spacing: MeoulSpacing.space12,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox.square(dimension: 40, child: cover),
            ),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: MeoulSpacing.space2,
                children: [
                  Text(
                    label,
                    style: MeoulTypography.microMedium.copyWith(
                      color: ColorTokens.neutral400,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    '$title — $artist',
                    style: MeoulTypography.bodyMedium.copyWith(
                      color: colors.textInverse,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
