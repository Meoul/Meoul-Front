import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:meoul/design_system/component/button/button_glass.dart';
import 'package:meoul/design_system/component/icon/meoul_icon.dart';
import 'package:meoul/design_system/component/icon/meoul_icons.dart';
import 'package:meoul/design_system/component/input/field.dart';
import 'package:meoul/design_system/theme/extension/theme_context.dart';
import 'package:meoul/design_system/theme/token/effect_tokens.dart';
import 'package:meoul/design_system/theme/token/layout_tokens.dart';
import 'package:meoul/design_system/theme/token/radius_tokens.dart';
import 'package:meoul/design_system/theme/token/spacing_tokens.dart';
import 'package:meoul/design_system/theme/token/typography_tokens.dart';

enum MeoulSearchFieldVariant {
  /// 밝은 회색 배경을 유지하는 기본형.
  filled,

  /// 현재 테마의 표면과 테두리를 사용한다.
  outlined,

  /// 어두운 배경 위에 놓는 유리형.
  glass,

  /// 지도 위에 띄우는 높이 48의 반투명 검색창.
  floating,
}

class MeoulSearchField extends StatelessWidget {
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
        return ButtonGlass(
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
                    width: 0.5,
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
            // Material 3이 아이콘과 텍스트 사이에 4를 더한다.
            right: 6,
            bottom: floating ? 0 : MeoulSpacing.space4,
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
                  // 지우기 아이콘은 두 높이에서 모두 위쪽 16에 놓인다.
                  padding: EdgeInsets.only(
                    top: floating ? MeoulSpacing.space4 : 0,
                    right: 7,
                    bottom: floating ? 0 : MeoulSpacing.space4,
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
