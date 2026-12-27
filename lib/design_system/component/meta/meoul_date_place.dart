import 'package:flutter/material.dart';
import 'package:meoul/design_system/theme/extension/theme_context.dart';
import 'package:meoul/design_system/theme/token/color_tokens.dart';
import 'package:meoul/design_system/theme/token/radius_tokens.dart';
import 'package:meoul/design_system/theme/token/spacing_tokens.dart';
import 'package:meoul/design_system/theme/token/typography_tokens.dart';

/// 날짜는 '오늘', '2026. 9. 29' 등 화면에서 준비한 문구를 받는다.
class MeoulDatePlace extends StatelessWidget {
  const MeoulDatePlace({super.key, required this.date, required this.place});

  final String date;
  final String place;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final foreground = dark
        ? context.colors.textSecondary
        : ColorTokens.neutral500;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: dark
                ? context.colors.borderSubtle
                : ColorTokens.dateBackground,
            borderRadius: BorderRadius.circular(MeoulRadius.full),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: MeoulSpacing.space8,
              vertical: 3,
            ),
            child: Text(
              date,
              style: MeoulTypography.numericChip.copyWith(
                fontFamilyFallback: const [MeoulTypography.baseFamily],
                color: foreground,
              ),
            ),
          ),
        ),
        Flexible(
          child: Text(
            place,
            style: MeoulTypography.captionRegular.copyWith(color: foreground),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
