import 'package:flutter/material.dart';
import 'package:meoul/design_system/component/button/button_glass.dart';
import 'package:meoul/design_system/theme/extension/meoul_colors.dart';
import 'package:meoul/design_system/theme/extension/theme_context.dart';
import 'package:meoul/design_system/theme/token/color_tokens.dart';
import 'package:meoul/design_system/theme/token/gradient_tokens.dart';
import 'package:meoul/design_system/theme/token/layout_tokens.dart';
import 'package:meoul/design_system/theme/token/radius_tokens.dart';
import 'package:meoul/design_system/theme/token/spacing_tokens.dart';
import 'package:meoul/design_system/theme/token/typography_tokens.dart';

enum MeoulButtonVariant {
  /// 포롱의 Tinted와 Glass on Light 모두 같은 단색을 쓴다.
  primary,

  /// 회색으로 채운 보조 버튼(Frost).
  secondary,
  ghost,

  /// 밝은 화면에서 사용하는 미리보기 버튼.
  outlined,

  /// 어두운 바탕 위의 Glass on Dark.
  glass,

  /// 어두운 화면과 시트에서 흰색을 16%로 올린 버튼.
  glassStrong,
  glassOutlined,
  clear,

  /// 배경이 비치는 강조 그라데이션.
  emphasis,
}

enum MeoulButtonSize {
  /// 화면 하단의 주요 동작.
  action(MeoulLayout.bottomButtonHeight, MeoulSpacing.space16),
  sheet(MeoulLayout.bottomSheetButtonHeight, MeoulSpacing.space16),
  large(52, 26),
  medium(44, MeoulSpacing.space20),
  small(36, MeoulSpacing.space16);

  const MeoulButtonSize(this.height, this.horizontalPadding);

  final double height;
  final double horizontalPadding;
}

/// 가로 폭은 부모가 결정한다. onPressed가 null이면 비활성화한다.
class MeoulButton extends StatelessWidget {
  const MeoulButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = MeoulButtonVariant.primary,
    this.size = MeoulButtonSize.action,
  });

  final String label;
  final VoidCallback? onPressed;
  final MeoulButtonVariant variant;
  final MeoulButtonSize size;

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
        borderRadius: ButtonGlass.outlineRadius,
      ),
      MeoulButtonVariant.emphasis => RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(26),
      ),
      _ => const StadiumBorder(),
    };

    final style =
        TextButton.styleFrom(
          shape: shape,
          textStyle: textStyle,
          foregroundColor: foreground,
          disabledForegroundColor: ColorTokens.neutral400,
          minimumSize: Size(MeoulLayout.minTouchTarget, size.height),
          padding: EdgeInsets.symmetric(
            horizontal: emphasis ? 26 : size.horizontalPadding,
          ),
          visualDensity: VisualDensity.standard,
          // 작은 버튼의 외형은 36으로 두고 터치 영역만 넓힌다.
          tapTargetSize: size == MeoulButtonSize.small
              ? MaterialTapTargetSize.padded
              : MaterialTapTargetSize.shrinkWrap,
          splashFactory: NoSplash.splashFactory,
          backgroundBuilder: _surface,
        ).copyWith(
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => _background(colors, states, dark: dark),
          ),
          overlayColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.pressed)) {
              return Colors.transparent;
            }
            if (states.contains(WidgetState.focused) ||
                states.contains(WidgetState.hovered)) {
              return foreground.withValues(alpha: 0.12);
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

  Color _background(
    MeoulColors colors,
    Set<WidgetState> states, {
    required bool dark,
  }) {
    if (states.contains(WidgetState.disabled)) {
      return variant == MeoulButtonVariant.ghost
          ? Colors.transparent
          : ColorTokens.glassFrost;
    }
    final pressed = states.contains(WidgetState.pressed);
    return switch (variant) {
      MeoulButtonVariant.primary =>
        pressed ? ColorTokens.buttonPrimaryPressed : colors.buttonTinted,
      MeoulButtonVariant.secondary =>
        pressed ? ColorTokens.buttonSecondaryPressed : ColorTokens.glassFrost,
      MeoulButtonVariant.ghost when pressed =>
        dark ? colors.borderSubtle : ColorTokens.neutral50,
      MeoulButtonVariant.ghost => Colors.transparent,
      MeoulButtonVariant.outlined =>
        pressed ? colors.borderSubtle : colors.bgSurface,
      _ => pressed ? ColorTokens.glassClear : Colors.transparent,
    };
  }

  Widget _surface(
    BuildContext context,
    Set<WidgetState> states,
    Widget? child,
  ) {
    final content = child!;
    if (states.contains(WidgetState.disabled)) return content;
    return switch (variant) {
      MeoulButtonVariant.glass => ButtonGlass(
        tint: ColorTokens.glassOnDark,
        child: content,
      ),
      MeoulButtonVariant.glassStrong => ButtonGlass(
        tint: ColorTokens.glassSurface,
        highlight: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x0B_FFFFFF), Color(0x00_FFFFFF)],
          stops: [0, 0.6],
        ),
        child: content,
      ),
      MeoulButtonVariant.glassOutlined => ButtonGlass(
        tint: ColorTokens.glassSurface,
        outlined: true,
        child: content,
      ),
      MeoulButtonVariant.clear => ButtonGlass(
        tint: ColorTokens.glassClear,
        highlight: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x0D_FFFFFF), Color(0x04_FFFFFF), Color(0x00_FFFFFF)],
          stops: [0, 0.35, 0.75],
        ),
        child: content,
      ),
      MeoulButtonVariant.emphasis => DecoratedBox(
        decoration: BoxDecoration(gradient: MeoulGradients.emphasis.scale(0.2)),
        child: content,
      ),
      _ => content,
    };
  }
}
