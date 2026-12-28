import 'package:flutter/material.dart';
import 'package:meoul/design_system/theme/extension/theme_context.dart';
import 'package:meoul/design_system/theme/token/layout_tokens.dart';
import 'package:meoul/design_system/theme/token/radius_tokens.dart';
import 'package:meoul/design_system/theme/token/typography_tokens.dart';

class MeoulBadge extends StatelessWidget {
  const MeoulBadge({super.key, this.label = 'NEW'});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.brandPrimary,
        borderRadius: BorderRadius.circular(MeoulRadius.sm),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: MeoulLayout.badgeHorizontalPadding,
          vertical: MeoulLayout.badgeVerticalPadding,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: MeoulTypography.microMedium.copyWith(color: colors.brandOn),
        ),
      ),
    );
  }
}
