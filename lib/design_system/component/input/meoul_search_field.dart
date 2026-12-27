import 'package:flutter/material.dart';
import 'package:meoul/design_system/component/icon/meoul_icon.dart';
import 'package:meoul/design_system/component/icon/meoul_icons.dart';
import 'package:meoul/design_system/component/input/field.dart';
import 'package:meoul/design_system/theme/extension/theme_context.dart';
import 'package:meoul/design_system/theme/token/color_tokens.dart';
import 'package:meoul/design_system/theme/token/effect_tokens.dart';
import 'package:meoul/design_system/theme/token/radius_tokens.dart';
import 'package:meoul/design_system/theme/token/spacing_tokens.dart';
import 'package:meoul/design_system/theme/token/typography_tokens.dart';

class MeoulSearchField extends StatelessWidget {
  const MeoulSearchField({
    super.key,
    required this.controller,
    required this.hintText,
    this.focusNode,
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String hintText;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.borderSubtle,
        borderRadius: BorderRadius.circular(MeoulRadius.lg),
        boxShadow: MeoulEffects.searchField,
      ),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        textInputAction: TextInputAction.search,
        textAlignVertical: TextAlignVertical.center,
        style: MeoulTypography.bodyMedium.copyWith(color: colors.textPrimary),
        cursorColor: colors.brandPrimary,
        decoration: InputDecoration(
          isDense: true,
          contentPadding: EdgeInsets.zero,
          border: InputBorder.none,
          hintText: hintText,
          hintStyle: MeoulTypography.bodyMedium.copyWith(
            color: colors.textDisabled,
          ),
          prefixIconConstraints: fieldIconConstraints,
          prefixIcon: const Padding(
            padding: EdgeInsets.only(
              left: MeoulSpacing.space16,
              // Material 3이 아이콘과 텍스트 사이에 4를 더한다.
              right: 6,
              bottom: MeoulSpacing.space4,
            ),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: MeoulIcon(
                MeoulIcons.inputSearch,
                color: ColorTokens.neutral500,
              ),
            ),
          ),
          suffixIconConstraints: fieldIconConstraints,
          suffixIcon: ValueListenableBuilder(
            valueListenable: controller,
            builder: (context, value, _) => value.text.isEmpty
                ? const SizedBox(width: MeoulSpacing.space16)
                : Padding(
                    padding: const EdgeInsets.only(right: 7),
                    child: Center(
                      widthFactor: 1,
                      heightFactor: 1,
                      child: FieldClearButton(
                        controller: controller,
                        icon: MeoulIcons.searchClear,
                        onChanged: onChanged,
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
