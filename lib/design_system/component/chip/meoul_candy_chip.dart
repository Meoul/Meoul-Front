import 'package:flutter/material.dart';
import 'package:meoul/design_system/component/button/button_glass.dart';
import 'package:meoul/design_system/component/chip/chip_value.dart';
import 'package:meoul/design_system/component/icon/meoul_icon.dart';
import 'package:meoul/design_system/component/icon/meoul_icons.dart';
import 'package:meoul/design_system/theme/extension/theme_context.dart';
import 'package:meoul/design_system/theme/token/layout_tokens.dart';
import 'package:meoul/design_system/theme/token/radius_tokens.dart';
import 'package:meoul/design_system/theme/token/spacing_tokens.dart';
import 'package:meoul/design_system/theme/token/typography_tokens.dart';

enum _CandyStyle { compact, balance, glass }

class MeoulCandyChip extends StatelessWidget {
  /// 상단 바 기본 중앙 정렬에 맞춘 높이 26의 충전 칩.
  const MeoulCandyChip({
    super.key,
    required this.count,
    required VoidCallback this.onCharge,
  }) : _style = _CandyStyle.compact,
       assert(count >= 0);

  /// 높이 30의 잔액 칩. onCharge를 생략하면 잔액만 표시한다.
  const MeoulCandyChip.balance({
    super.key,
    required this.count,
    this.onCharge,
    bool glass = false,
  }) : _style = glass ? _CandyStyle.glass : _CandyStyle.balance,
       assert(count >= 0);

  final int count;
  final VoidCallback? onCharge;
  final _CandyStyle _style;

  bool get _compact => _style == _CandyStyle.compact;

  @override
  Widget build(BuildContext context) {
    final charge = onCharge;
    final chip = ExcludeSemantics(child: _surface(context));
    return Semantics(
      container: true,
      button: charge != null,
      label: charge == null ? '별사탕 잔액' : '별사탕 충전',
      value: '$count개 보유',
      child: Material(
        type: MaterialType.transparency,
        child: charge == null
            ? chip
            : InkWell(
                onTap: charge,
                borderRadius: BorderRadius.circular(MeoulRadius.full),
                child: SizedBox(
                  height: MeoulLayout.minTouchTarget,
                  child: Center(widthFactor: 1, child: chip),
                ),
              ),
      ),
    );
  }

  Widget _surface(BuildContext context) {
    final colors = context.colors;
    final content = _content(context);
    if (_compact) {
      return Ink(
        height: MeoulLayout.candyChipHeight,
        padding: const EdgeInsets.only(
          left: MeoulLayout.candyChipGap,
          right: MeoulSpacing.space4,
        ),
        decoration: BoxDecoration(
          color: colors.candyChipBackground,
          borderRadius: BorderRadius.circular(MeoulRadius.full),
        ),
        child: content,
      );
    }

    final radius = BorderRadius.circular(MeoulRadius.candyBalanceChip);
    const padding = EdgeInsets.only(
      left: MeoulSpacing.space8,
      right: MeoulSpacing.space4,
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(
        minWidth: MeoulLayout.candyBalanceMinWidth,
      ),
      child: _style == _CandyStyle.glass
          ? ButtonGlass(
              tint: colors.glassSurface,
              outlined: true,
              borderRadius: radius,
              child: Container(
                height: MeoulLayout.candyBalanceChipHeight,
                // 유리 테두리는 직접 그리므로 일반형과 같은 1만큼 여백을 확보한다.
                padding: padding.add(const EdgeInsets.all(1)),
                child: content,
              ),
            )
          : Ink(
              height: MeoulLayout.candyBalanceChipHeight,
              padding: padding,
              decoration: BoxDecoration(
                color: colors.bgSurface,
                borderRadius: radius,
                border: Border.all(color: colors.borderSubtle),
              ),
              child: content,
            ),
    );
  }

  Widget _content(BuildContext context) {
    final colors = context.colors;
    final foreground = switch (_style) {
      _CandyStyle.compact => colors.candyChipForeground,
      _CandyStyle.balance => colors.textPrimary,
      _CandyStyle.glass => colors.textInverse,
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: _compact
          ? MeoulLayout.candyChipGap
          : MeoulLayout.candyBalanceGap,
      children: [
        Image.asset(
          'assets/images/meoul_candy_ice.png',
          width: MeoulLayout.candyChipIconSize,
          height: MeoulLayout.candyChipIconSize,
          excludeFromSemantics: true,
        ),
        Flexible(
          child: ChipValue(
            text: '$count',
            color: foreground,
            minWidth: _compact
                ? MeoulLayout.candyChipMinLabelWidth
                : MeoulLayout.candyBalanceMinLabelWidth,
            style: _compact
                ? MeoulTypography.microMedium
                : MeoulTypography.captionMedium,
          ),
        ),
        if (onCharge != null) _chargeIcon(context),
      ],
    );
  }

  Widget _chargeIcon(BuildContext context) {
    final colors = context.colors;
    final size = _compact
        ? MeoulLayout.candyChipIconSize
        : MeoulLayout.candyChargeSize;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _compact ? colors.brandPrimary : colors.candyChargeBackground,
      ),
      child: _compact
          ? MeoulIcon(
              MeoulIcons.plus,
              size: MeoulLayout.candyChipPlusSize,
              color: colors.brandOn,
            )
          : Text(
              '+',
              textScaler: TextScaler.noScaling,
              style: MeoulTypography.numericSmall.copyWith(
                color: _style == _CandyStyle.glass
                    ? colors.candyChargeOnGlass
                    : colors.textPrimary,
              ),
            ),
    );
  }
}
