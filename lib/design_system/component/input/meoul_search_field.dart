import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:meoul/design_system/component/icon/meoul_icon.dart';
import 'package:meoul/design_system/component/icon/meoul_icons.dart';
import 'package:meoul/design_system/component/input/field.dart';
import 'package:meoul/design_system/component/surface/glass_panel.dart';
import 'package:meoul/design_system/theme/extension/theme_context.dart';
import 'package:meoul/design_system/theme/token/effect_tokens.dart';
import 'package:meoul/design_system/theme/token/layout_tokens.dart';
import 'package:meoul/design_system/theme/token/radius_tokens.dart';
import 'package:meoul/design_system/theme/token/spacing_tokens.dart';
import 'package:meoul/design_system/theme/token/typography_tokens.dart';

enum MeoulSearchFieldVariant { filled, outlined, glass, floating }

class MeoulSearchField extends StatelessWidget {
  // 아이콘과 입력 글자 사이 10px 중 4px은 Material 3이 추가한다.
  static const _searchIconRightPadding = 6.0;
  static const _clearButtonRightPadding = 7.0;

  const MeoulSearchField({
    super.key,
    required this.controller,
    required this.hintText,
    this.variant = MeoulSearchFieldVariant.filled,
    this.focusNode,
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String hintText;
  final MeoulSearchFieldVariant variant;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final field = _input(context);
    switch (variant) {
      case MeoulSearchFieldVariant.filled:
      case MeoulSearchFieldVariant.outlined:
        final outlined = variant == MeoulSearchFieldVariant.outlined;
        return DecoratedBox(
          decoration: BoxDecoration(
            color: outlined ? colors.bgSurface : colors.searchFilledBackground,
            border: outlined ? Border.all(color: colors.borderDefault) : null,
            borderRadius: BorderRadius.circular(
              outlined ? MeoulRadius.outlinedSearchField : MeoulRadius.lg,
            ),
            boxShadow: MeoulEffects.searchField,
          ),
          child: field,
        );
      case MeoulSearchFieldVariant.glass:
        return GlassPanel(
          tint: colors.glassOnDark,
          blurRadius: MeoulEffects.searchGlassRadius,
          borderRadius: BorderRadius.circular(MeoulRadius.xxl),
          child: field,
        );
      case MeoulSearchFieldVariant.floating:
        final radius = BorderRadius.circular(MeoulRadius.floatingSearchField);
        const sigma = MeoulEffects.floatingSearchBlurSigma;
        return DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: MeoulEffects.floatingSearchField,
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.searchFloatingBackground,
                  border: Border.all(
                    color: colors.searchFloatingBorder,
                    width: MeoulLayout.floatingSearchBorderWidth,
                  ),
                  borderRadius: radius,
                ),
                child: field,
              ),
            ),
          ),
        );
    }
  }

  TextField _input(BuildContext context) {
    final colors = context.colors;
    final floating = variant == MeoulSearchFieldVariant.floating;
    final iconBottomPadding = floating
        ? MeoulSpacing.space0
        : MeoulSpacing.space4;
    final constraints = floating
        ? const BoxConstraints(minHeight: MeoulLayout.floatingSearchHeight)
        : fieldIconConstraints;
    final foreground = switch (variant) {
      // 두 배경은 다크 모드에서도 밝게 유지된다.
      MeoulSearchFieldVariant.filled ||
      MeoulSearchFieldVariant.floating => colors.brandBlack,
      MeoulSearchFieldVariant.outlined => colors.textPrimary,
      MeoulSearchFieldVariant.glass => colors.textPrimaryOnDark,
    };
    final disabled = variant == MeoulSearchFieldVariant.glass
        ? colors.textDisabledOnDark
        : colors.textDisabled;
    return TextField(
      controller: controller,
      focusNode: focusNode,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      textInputAction: TextInputAction.search,
      textAlignVertical: TextAlignVertical.center,
      style: MeoulTypography.bodyMedium.copyWith(color: foreground),
      cursorColor: colors.brandPrimary,
      decoration: InputDecoration(
        isDense: true,
        contentPadding: EdgeInsets.zero,
        border: InputBorder.none,
        hintText: hintText,
        hintStyle: MeoulTypography.bodyMedium.copyWith(
          color: floating ? colors.contentMuted : disabled,
        ),
        prefixIconConstraints: constraints,
        prefixIcon: Padding(
          padding: EdgeInsets.only(
            left: MeoulSpacing.space16,
            right: _searchIconRightPadding,
            bottom: iconBottomPadding,
          ),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: MeoulIcon(
              MeoulIcons.inputSearch,
              color: colors.contentMuted,
            ),
          ),
        ),
        suffixIconConstraints: constraints,
        suffixIcon: ValueListenableBuilder(
          valueListenable: controller,
          builder: (context, value, _) => value.text.isEmpty
              ? const SizedBox(width: MeoulSpacing.space16)
              : Padding(
                  // 검색창 높이가 달라도 지우기 아이콘의 상단 위치를 맞춘다.
                  padding: EdgeInsets.only(
                    top: floating ? MeoulSpacing.space4 : MeoulSpacing.space0,
                    right: _clearButtonRightPadding,
                    bottom: iconBottomPadding,
                  ),
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: FieldClearButton(
                      controller: controller,
                      icon: MeoulIcons.searchClear,
                      color: disabled,
                      onChanged: onChanged,
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}
