import 'package:flutter/material.dart';
import 'package:meoul/design_system/component/icon/meoul_icon.dart';
import 'package:meoul/design_system/component/icon/meoul_icons.dart';
import 'package:meoul/design_system/component/input/field.dart';
import 'package:meoul/design_system/theme/extension/theme_context.dart';
import 'package:meoul/design_system/theme/token/color_tokens.dart';
import 'package:meoul/design_system/theme/token/layout_tokens.dart';
import 'package:meoul/design_system/theme/token/radius_tokens.dart';
import 'package:meoul/design_system/theme/token/spacing_tokens.dart';
import 'package:meoul/design_system/theme/token/typography_tokens.dart';

/// 선택 목록과 시트의 표시 방법은 onTap에서 결정한다.
class MeoulSelectField extends StatelessWidget {
  const MeoulSelectField({
    super.key,
    required this.label,
    required this.hintText,
    required this.onTap,
    this.value,
    this.showCheck = false,
  });

  final String label;
  final String hintText;
  final VoidCallback? onTap;
  final String? value;
  final bool showCheck;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final filled = value?.isNotEmpty ?? false;
    final style = filled
        ? MeoulTypography.bodyMedium
        : MeoulTypography.bodyRegular;
    final radius = BorderRadius.circular(MeoulRadius.lg);
    return FieldLabel(
      label: label,
      child: Semantics(
        button: true,
        enabled: onTap != null,
        child: Material(
          color: colors.bgSurface,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(color: colors.borderDefault),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: Container(
              constraints: const BoxConstraints(
                minHeight: MeoulLayout.inputHeight,
              ),
              padding: const EdgeInsets.only(
                left: MeoulSpacing.space20,
                right: MeoulSpacing.space16,
              ),
              child: Row(
                spacing: MeoulSpacing.space8,
                children: [
                  Expanded(
                    child: Text(
                      filled ? value! : hintText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: style.copyWith(
                        color: filled && onTap != null
                            ? colors.textPrimary
                            : colors.textDisabled,
                      ),
                    ),
                  ),
                  if (filled && showCheck)
                    MeoulIcon(
                      MeoulIcons.check,
                      size: 20,
                      color: colors.feedbackSuccess,
                    )
                  else
                    const RotatedBox(
                      quarterTurns: 1,
                      child: MeoulIcon(
                        MeoulIcons.chevronRight,
                        size: 20,
                        color: ColorTokens.neutral500,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
