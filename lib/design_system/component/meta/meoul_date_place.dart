import 'package:flutter/material.dart';
import 'package:meoul/design_system/theme/extension/theme_context.dart';
import 'package:meoul/design_system/theme/token/typography_tokens.dart';

class MeoulDatePlace extends StatelessWidget {
  const MeoulDatePlace({super.key, required this.date, required this.place});

  final String date;
  final String place;

  @override
  Widget build(BuildContext context) {
    return Text(
      '$date · $place',
      style: MeoulTypography.microMedium.copyWith(
        color: context.colors.datePlaceForeground,
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}
