import 'package:flutter/material.dart';
import 'package:meoul/design_system/component/surface/glass_surface.dart';
import 'package:meoul/design_system/theme/extension/theme_context.dart';
import 'package:meoul/design_system/theme/token/color_tokens.dart';
import 'package:meoul/design_system/theme/token/gradient_tokens.dart';
import 'package:meoul/design_system/theme/token/layout_tokens.dart';
import 'package:meoul/design_system/theme/token/radius_tokens.dart';
import 'package:meoul/design_system/theme/token/spacing_tokens.dart';
import 'package:meoul/design_system/theme/token/typography_tokens.dart';

enum MeoulButtonVariant { primary, secondary, glass, emphasis }

enum MeoulButtonSize { large, medium }

/// 가로 폭은 부모가 결정한다. onPressed가 null이면 비활성화한다.
class MeoulButton extends StatelessWidget {
  const MeoulButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = MeoulButtonVariant.primary,
    this.size = MeoulButtonSize.large,
    this.transparent = false,
  }) : assert(!transparent || variant == MeoulButtonVariant.secondary);

  final String label;
  final VoidCallback? onPressed;
  final MeoulButtonVariant variant;
  final MeoulButtonSize size;

  /// 배경이 비치는 보조 버튼에만 사용한다.
  final bool transparent;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final large = size == MeoulButtonSize.large;
    final secondary = variant == MeoulButtonVariant.secondary;
    final enabled = onPressed != null;
    final glass = enabled && variant == MeoulButtonVariant.glass;
    final radius = BorderRadius.circular(
      large && secondary ? 26 : MeoulRadius.md,
    );
    final style = large
        ? MeoulTypography.subtitle
        : MeoulTypography.captionMedium;
    final foreground = !enabled
        ? ColorTokens.neutral400
        : switch (variant) {
            MeoulButtonVariant.secondary =>
              transparent ? colors.textPrimary : colors.brandBlack,
            MeoulButtonVariant.glass => colors.textPrimary,
            _ => colors.brandOn,
          };
    final button = Semantics(
      container: true,
      button: true,
      enabled: enabled,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: radius,
          onTap: onPressed,
          overlayColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.pressed)) {
              return foreground.withValues(alpha: 0.12);
            }
            return null;
          }),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: large
                  ? MeoulLayout.bottomButtonHeight
                  : MeoulLayout.bottomSheetButtonHeight,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: large && !transparent ? 26 : MeoulSpacing.space20,
              ),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: style.copyWith(color: foreground),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    if (glass) return GlassSurface(borderRadius: radius, child: button);
    final emphasis = enabled && variant == MeoulButtonVariant.emphasis;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        color: switch (variant) {
          MeoulButtonVariant.secondary => transparent ? null : colors.brandOn,
          _ => enabled ? colors.brandBlack : ColorTokens.neutral100,
        },
        gradient: emphasis ? MeoulGradients.emphasis : null,
        border: secondary
            ? Border.all(
                color: enabled ? colors.borderDefault : colors.borderSubtle,
                width: 1.5,
              )
            : null,
      ),
      child: button,
    );
  }
}
