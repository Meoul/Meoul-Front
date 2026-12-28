import 'package:flutter/material.dart';
import 'package:meoul/design_system/component/surface/glass_panel.dart';
import 'package:meoul/design_system/theme/extension/meoul_colors.dart';
import 'package:meoul/design_system/theme/extension/theme_context.dart';
import 'package:meoul/design_system/theme/token/gradient_tokens.dart';
import 'package:meoul/design_system/theme/token/layout_tokens.dart';
import 'package:meoul/design_system/theme/token/radius_tokens.dart';
import 'package:meoul/design_system/theme/token/spacing_tokens.dart';
import 'package:meoul/design_system/theme/token/typography_tokens.dart';

enum MeoulButtonVariant {
  /// 시안의 Tinted와 Glass on Light는 같은 단색이라 하나로 묶었다.
  primary,
  secondary,
  ghost,
  outlined,
  glass,
  glassStrong,
  glassOutlined,
  clear,
  emphasis,
}

enum MeoulButtonSize {
  action(MeoulLayout.bottomButtonHeight, MeoulSpacing.space16),
  sheet(MeoulLayout.bottomSheetButtonHeight, MeoulSpacing.space16),
  large(MeoulLayout.largeButtonHeight, MeoulLayout.wideButtonHorizontalPadding),
  medium(MeoulLayout.mediumButtonHeight, MeoulSpacing.space20),
  small(MeoulLayout.smallButtonHeight, MeoulSpacing.space16);

  const MeoulButtonSize(this.height, this.horizontalPadding);

  final double height;
  final double horizontalPadding;
}

class MeoulButton extends StatelessWidget {
  static const _hoverAndFocusOpacity = 0.12;
  static const _emphasisGradientOpacity = 0.2;

  const MeoulButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = MeoulButtonVariant.primary,
    this.size = MeoulButtonSize.action,
  }) : _step = false;

  const MeoulButton.step({
    super.key,
    required this.label,
    required this.onPressed,
  }) : variant = MeoulButtonVariant.primary,
       size = onPressed == null
           ? MeoulButtonSize.large
           : MeoulButtonSize.action,
       _step = true;

  final String label;
  final VoidCallback? onPressed;
  final MeoulButtonVariant variant;
  final MeoulButtonSize size;
  final bool _step;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final emphasis = variant == MeoulButtonVariant.emphasis;
    final textStyle = switch (size) {
      MeoulButtonSize.small => MeoulTypography.captionMedium,
      MeoulButtonSize.large ||
      MeoulButtonSize.medium => MeoulTypography.bodyMedium,
      _ => switch (variant) {
        MeoulButtonVariant.outlined ||
        MeoulButtonVariant.glassOutlined ||
        MeoulButtonVariant.emphasis => MeoulTypography.bodyMedium,
        _ => MeoulTypography.buttonLabel,
      },
    };
    final foreground = switch (variant) {
      MeoulButtonVariant.secondary =>
        dark ? colors.textPrimary : colors.buttonTinted,
      MeoulButtonVariant.ghost => colors.textSecondary,
      MeoulButtonVariant.outlined => colors.textPrimary,
      _ => colors.textInverse,
    };
    final shape = switch (variant) {
      MeoulButtonVariant.outlined => RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(MeoulRadius.lg),
        side: BorderSide(color: colors.borderDefault),
      ),
      MeoulButtonVariant.glassOutlined => const RoundedRectangleBorder(
        borderRadius: GlassPanel.outlineRadius,
      ),
      MeoulButtonVariant.emphasis => RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(MeoulRadius.emphasisButton),
      ),
      _ => const StadiumBorder(),
    };

    final style =
        TextButton.styleFrom(
          shape: shape,
          textStyle: textStyle,
          foregroundColor: foreground,
          disabledForegroundColor: colors.buttonDisabledLabel,
          minimumSize: Size(MeoulLayout.minTouchTarget, size.height),
          padding: EdgeInsets.symmetric(
            horizontal: emphasis
                ? MeoulLayout.wideButtonHorizontalPadding
                : size.horizontalPadding,
          ),
          visualDensity: VisualDensity.standard,
          // 작은 버튼은 표시 높이를 유지하면서 터치 영역만 넓힌다.
          tapTargetSize: size == MeoulButtonSize.small
              ? MaterialTapTargetSize.padded
              : MaterialTapTargetSize.shrinkWrap,
          splashFactory: NoSplash.splashFactory,
          backgroundBuilder: _surface,
        ).copyWith(
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => _background(colors, states),
          ),
          overlayColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.pressed)) {
              return Colors.transparent;
            }
            if (states.contains(WidgetState.focused) ||
                states.contains(WidgetState.hovered)) {
              return foreground.withValues(alpha: _hoverAndFocusOpacity);
            }
            return null;
          }),
        );
    return TextButton(
      onPressed: onPressed,
      style: style,
      child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
  }

  Color _background(MeoulColors colors, Set<WidgetState> states) {
    if (states.contains(WidgetState.disabled)) {
      if (_step) return colors.stepButtonDisabledBackground;
      return variant == MeoulButtonVariant.ghost
          ? Colors.transparent
          : colors.glassFrost;
    }
    final pressed = states.contains(WidgetState.pressed);
    return switch (variant) {
      MeoulButtonVariant.primary =>
        pressed ? colors.buttonPrimaryPressed : colors.buttonTinted,
      MeoulButtonVariant.secondary =>
        pressed ? colors.buttonSecondaryPressed : colors.glassFrost,
      MeoulButtonVariant.ghost when pressed => colors.buttonGhostPressed,
      MeoulButtonVariant.ghost => Colors.transparent,
      MeoulButtonVariant.outlined =>
        pressed ? colors.bgControl : colors.bgSurface,
      _ => pressed ? colors.glassClear : Colors.transparent,
    };
  }

  Widget _surface(
    BuildContext context,
    Set<WidgetState> states,
    Widget? child,
  ) {
    final content = child!;
    if (states.contains(WidgetState.disabled)) return content;
    final colors = context.colors;
    return switch (variant) {
      MeoulButtonVariant.glass => GlassPanel(
        tint: colors.glassOnDark,
        child: content,
      ),
      MeoulButtonVariant.glassStrong => GlassPanel(
        tint: colors.glassSurface,
        highlight: MeoulGradients.glassStrongHighlight,
        child: content,
      ),
      MeoulButtonVariant.glassOutlined => GlassPanel(
        tint: colors.glassSurface,
        outlined: true,
        child: content,
      ),
      MeoulButtonVariant.clear => GlassPanel(
        tint: colors.glassClear,
        highlight: MeoulGradients.glassClearHighlight,
        child: content,
      ),
      MeoulButtonVariant.emphasis => DecoratedBox(
        decoration: BoxDecoration(
          gradient: MeoulGradients.emphasis.scale(_emphasisGradientOpacity),
        ),
        child: content,
      ),
      _ => content,
    };
  }
}
