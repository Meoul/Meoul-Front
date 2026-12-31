import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:meoul/design_system/component/button/meoul_icon_button.dart';
import 'package:meoul/design_system/component/icon/meoul_icons.dart';
import 'package:meoul/design_system/component/layout/meoul_system_ui.dart';
import 'package:meoul/design_system/theme/extension/theme_context.dart';
import 'package:meoul/design_system/theme/token/layout_tokens.dart';
import 'package:meoul/design_system/theme/token/spacing_tokens.dart';
import 'package:meoul/design_system/theme/token/typography_tokens.dart';

enum MeoulNavBarTrailingPlacement {
  center,

  /// 크기가 다른 칩도 위쪽 기준선을 맞춘다.
  chip,
}

class MeoulNavBar extends StatelessWidget implements PreferredSizeWidget {
  static const _missingLabel = '뒤로가기와 닫기 외의 버튼에는 leadingLabel을 지정하세요.';

  const MeoulNavBar({
    super.key,
    this.title,
    this.leadingIcon = MeoulIcons.chevronLeft,
    this.leadingLabel,
    this.onLeadingPressed,
    this.trailing,
    this.trailingPlacement = MeoulNavBarTrailingPlacement.center,
    this.foregroundColor,
    this.statusBarBackgroundBrightness,
  }) : _wordmark = false,
       assert(
         onLeadingPressed == null ||
             leadingIcon == MeoulIcons.chevronLeft ||
             leadingIcon == MeoulIcons.close ||
             (leadingLabel != null && leadingLabel != ''),
         _missingLabel,
       );

  const MeoulNavBar.wordmark({
    super.key,
    this.leadingIcon = MeoulIcons.chevronLeft,
    this.leadingLabel,
    this.onLeadingPressed,
    this.trailing,
    this.trailingPlacement = MeoulNavBarTrailingPlacement.center,
    this.foregroundColor,
    this.statusBarBackgroundBrightness,
  }) : title = null,
       _wordmark = true,
       assert(
         onLeadingPressed == null ||
             leadingIcon == MeoulIcons.chevronLeft ||
             leadingIcon == MeoulIcons.close ||
             (leadingLabel != null && leadingLabel != ''),
         _missingLabel,
       );

  final String? title;

  final MeoulIcons leadingIcon;

  /// 뒤로가기와 닫기 외에는 기본 접근성 라벨이 없어 직접 지정해야 한다.
  final String? leadingLabel;
  final VoidCallback? onLeadingPressed;
  final Widget? trailing;
  final MeoulNavBarTrailingPlacement trailingPlacement;
  final Color? foregroundColor;

  /// 상태바 뒤의 배경이 테마와 다를 때 지정한다. [foregroundColor]와 독립적이다.
  final Brightness? statusBarBackgroundBrightness;
  final bool _wordmark;

  @override
  Size get preferredSize => const Size.fromHeight(MeoulLayout.navBarHeight);

  String get _buttonLabel {
    final label = leadingLabel?.trim();
    if (label != null && label.isNotEmpty) return label;
    return switch (leadingIcon) {
      MeoulIcons.chevronLeft => '뒤로가기',
      MeoulIcons.close => '닫기',
      _ => '추가 동작',
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color =
        foregroundColor ??
        (Theme.of(context).brightness == Brightness.dark
            ? colors.textInverse
            : colors.textPrimary);
    final hasTitle = title?.trim().isNotEmpty ?? false;
    final bar = SafeArea(
      bottom: false,
      child: SizedBox(
        height: preferredSize.height,
        child: CustomMultiChildLayout(
          delegate: _NavBarLayout(trailingPlacement),
          children: [
            if (onLeadingPressed != null)
              LayoutId(
                id: _Slot.leading,
                child: MeoulIconButton(
                  icon: leadingIcon,
                  label: _buttonLabel,
                  color: color,
                  onPressed: onLeadingPressed,
                ),
              ),
            if (_wordmark || hasTitle)
              LayoutId(
                id: _Slot.title,
                child: Semantics(
                  header: true,
                  label: _wordmark ? '머울' : null,
                  child: _wordmark
                      ? _Wordmark(color: color)
                      : Text(
                          title!,
                          style: MeoulTypography.subtitle.copyWith(
                            color: color,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                ),
              ),
            if (trailing != null)
              LayoutId(id: _Slot.trailing, child: trailing!),
          ],
        ),
      ),
    );
    return MeoulSystemUi(
      statusBarBackgroundBrightness: statusBarBackgroundBrightness,
      child: bar,
    );
  }
}

enum _Slot { leading, title, trailing }

/// 제목이 화면 중앙에 오도록 좌우 여백을 더 넓은 쪽에 맞춘다.
class _NavBarLayout extends MultiChildLayoutDelegate {
  _NavBarLayout(this.trailingPlacement);

  final MeoulNavBarTrailingPlacement trailingPlacement;

  @override
  void performLayout(Size size) {
    final loose = BoxConstraints.loose(size);
    var inset = MeoulLayout.screenPadding;
    if (hasChild(_Slot.leading)) {
      const left =
          MeoulLayout.screenPadding -
          (MeoulLayout.minTouchTarget - MeoulLayout.iconButtonIconSize) / 2;
      final button = layoutChild(_Slot.leading, loose);
      positionChild(
        _Slot.leading,
        Offset(left, (size.height - button.height) / 2),
      );
      inset = left + button.width + MeoulSpacing.space8;
    }
    if (hasChild(_Slot.trailing)) {
      const right = MeoulLayout.navBarTrailingInset;
      // 가용 폭을 모두 쓰는 위젯을 받아도 가운데 제목 자리는 남긴다.
      final available = hasChild(_Slot.title)
          ? (size.width - MeoulLayout.minTouchTarget) / 2 - MeoulSpacing.space8
          : size.width - inset;
      final end = layoutChild(
        _Slot.trailing,
        loose.copyWith(maxWidth: math.max(0, available - right)),
      );
      final freeHeight = size.height - end.height;
      final top = switch (trailingPlacement) {
        MeoulNavBarTrailingPlacement.center => freeHeight / 2,
        MeoulNavBarTrailingPlacement.chip => math.min(
          MeoulLayout.navBarChipTop,
          freeHeight,
        ),
      };
      positionChild(
        _Slot.trailing,
        Offset(size.width - right - end.width, top),
      );
      inset = math.max(inset, right + end.width + MeoulSpacing.space8);
    }
    if (hasChild(_Slot.title)) {
      final title = layoutChild(
        _Slot.title,
        loose.copyWith(maxWidth: math.max(0, size.width - 2 * inset)),
      );
      positionChild(
        _Slot.title,
        Offset(
          (size.width - title.width) / 2,
          ((size.height - title.height) / 2).ceilToDouble(),
        ),
      );
    }
  }

  @override
  bool shouldRelayout(_NavBarLayout oldDelegate) =>
      trailingPlacement != oldDelegate.trailingPlacement;
}

class _Wordmark extends StatelessWidget {
  static const _symbolGap = 5.6;

  const _Wordmark({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    final tint = ColorFilter.mode(color, BlendMode.srcIn);
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: _symbolGap,
        children: [
          SvgPicture.asset(
            'assets/images/meoul_symbol.svg',
            colorFilter: tint,
            excludeFromSemantics: true,
          ),
          SvgPicture.asset(
            'assets/images/meoul_wordmark.svg',
            colorFilter: tint,
            excludeFromSemantics: true,
          ),
        ],
      ),
    );
  }
}
