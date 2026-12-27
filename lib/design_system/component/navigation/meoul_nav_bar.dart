import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:meoul/design_system/component/button/meoul_icon_button.dart';
import 'package:meoul/design_system/component/icon/meoul_icons.dart';
import 'package:meoul/design_system/theme/extension/theme_context.dart';
import 'package:meoul/design_system/theme/token/layout_tokens.dart';
import 'package:meoul/design_system/theme/token/spacing_tokens.dart';
import 'package:meoul/design_system/theme/token/typography_tokens.dart';

enum MeoulNavBarTrailingPlacement {
  center,

  /// 크기가 다른 칩도 위쪽 기준선을 맞춘다.
  chip,
}

/// Scaffold.appBar에서 상단 안전 영역을 포함한다. 화면이 이동 동작을 결정한다.
/// onLeadingPressed를 생략하면 왼쪽 버튼을 숨긴다.
class MeoulNavBar extends StatelessWidget implements PreferredSizeWidget {
  const MeoulNavBar({
    super.key,
    this.title,
    this.leadingIcon = MeoulIcons.chevronLeft,
    this.leadingLabel,
    this.onLeadingPressed,
    this.trailing,
    this.trailingPlacement = MeoulNavBarTrailingPlacement.center,
    this.foregroundColor,
  }) : _wordmark = false;

  const MeoulNavBar.wordmark({
    super.key,
    this.leadingIcon = MeoulIcons.chevronLeft,
    this.leadingLabel,
    this.onLeadingPressed,
    this.trailing,
    this.trailingPlacement = MeoulNavBarTrailingPlacement.center,
    this.foregroundColor,
  }) : title = null,
       _wordmark = true;

  final String? title;

  /// 뒤로가기·닫기 외의 아이콘은 leadingLabel을 함께 지정한다.
  final MeoulIcons leadingIcon;
  final String? leadingLabel;
  final VoidCallback? onLeadingPressed;

  /// 오른쪽 위젯의 상태와 동작은 호출자가 관리한다.
  final Widget? trailing;
  final MeoulNavBarTrailingPlacement trailingPlacement;

  /// 사진 위처럼 앱 테마와 화면 배경의 밝기가 다를 때 지정한다.
  final Color? foregroundColor;
  final bool _wordmark;

  @override
  Size get preferredSize => const Size.fromHeight(MeoulLayout.navBarHeight);

  String get _buttonLabel =>
      leadingLabel ??
      switch (leadingIcon) {
        MeoulIcons.chevronLeft => '뒤로가기',
        MeoulIcons.close => '닫기',
        _ => throw ArgumentError('다른 아이콘은 leadingLabel을 지정해야 합니다.'),
      };

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color =
        foregroundColor ??
        (Theme.of(context).brightness == Brightness.dark
            ? colors.textInverse
            : colors.textPrimary);
    final hasTitle = title?.trim().isNotEmpty ?? false;
    return SafeArea(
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
  }
}

enum _Slot { leading, title, trailing }

/// 좌우 슬롯 중 넓은 쪽만큼 양쪽을 비워 긴 제목도 화면의 중앙을 유지한다.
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
  const _Wordmark({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    final tint = ColorFilter.mode(color, BlendMode.srcIn);
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 5.6,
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
