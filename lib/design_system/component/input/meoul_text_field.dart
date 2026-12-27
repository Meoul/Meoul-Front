import 'package:flutter/material.dart';
import 'package:meoul/design_system/component/icon/meoul_icon.dart';
import 'package:meoul/design_system/component/icon/meoul_icons.dart';
import 'package:meoul/design_system/component/input/field.dart';
import 'package:meoul/design_system/theme/extension/theme_context.dart';
import 'package:meoul/design_system/theme/token/color_tokens.dart';
import 'package:meoul/design_system/theme/token/radius_tokens.dart';
import 'package:meoul/design_system/theme/token/spacing_tokens.dart';
import 'package:meoul/design_system/theme/token/typography_tokens.dart';

/// 검증 결과는 화면에서 전달한다. 컨트롤러와 포커스 노드는 호출자가 관리한다.
class MeoulTextField extends StatelessWidget {
  const MeoulTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.hintText,
    this.focusNode,
    this.helperText,
    this.successText,
    this.errorText,
    this.maxLength,
    this.onChanged,
    this.onSubmitted,
    this.textInputAction,
    this.enabled = true,
  }) : assert(errorText == null || successText == null),
       assert(maxLength == null || maxLength > 0);

  final TextEditingController controller;
  final String label;
  final String hintText;
  final FocusNode? focusNode;
  final String? helperText;
  final String? successText;
  final String? errorText;
  final int? maxLength;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputAction? textInputAction;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final invalid = errorText != null;
    final helper = errorText ?? successText ?? helperText;
    final helperColor = invalid
        ? colors.feedbackDanger
        : successText != null
        ? colors.feedbackSuccess
        : ColorTokens.neutral500;
    final border = OutlineInputBorder(
      gapPadding: 0,
      borderRadius: BorderRadius.circular(MeoulRadius.lg),
      borderSide: invalid
          ? BorderSide(color: colors.feedbackDanger, width: 1.5)
          : BorderSide(color: colors.borderDefault),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: MeoulSpacing.space8,
      children: [
        FieldLabel(
          label: label,
          child: Focus(
            canRequestFocus: false,
            child: ValueListenableBuilder(
              valueListenable: controller,
              builder: (context, value, _) {
                final focused = Focus.of(context).hasFocus;
                return TextField(
                  controller: controller,
                  focusNode: focusNode,
                  enabled: enabled,
                  maxLength: maxLength,
                  onChanged: onChanged,
                  onSubmitted: onSubmitted,
                  textInputAction: textInputAction,
                  textAlignVertical: TextAlignVertical.center,
                  style: MeoulTypography.bodyMedium.copyWith(
                    color: enabled ? colors.textPrimary : colors.textDisabled,
                  ),
                  cursorColor: colors.brandPrimary,
                  cursorHeight: 20,
                  cursorWidth: 1.5,
                  decoration: InputDecoration(
                    isDense: true,
                    filled: true,
                    fillColor: colors.bgSurface,
                    contentPadding: const EdgeInsets.only(
                      left: MeoulSpacing.space20,
                    ),
                    hintText: hintText,
                    hintStyle: MeoulTypography.bodyRegular.copyWith(
                      color: colors.textDisabled,
                    ),
                    counterText: '',
                    border: border,
                    enabledBorder: border,
                    disabledBorder: border,
                    focusedBorder: invalid
                        ? border
                        : border.copyWith(
                            borderSide: BorderSide(
                              color: colors.textPrimary,
                              width: 2,
                            ),
                          ),
                    suffixIconConstraints: fieldIconConstraints,
                    suffixIcon: Center(
                      widthFactor: 1,
                      heightFactor: 1,
                      child: _suffix(context, focused, value.text),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        if (helper != null)
          Semantics(
            liveRegion: true,
            child: Text(
              helper,
              style: MeoulTypography.microMedium.copyWith(color: helperColor),
            ),
          ),
      ],
    );
  }

  Widget _suffix(BuildContext context, bool focused, String text) {
    if (errorText != null || successText != null) {
      final error = errorText != null;
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: MeoulSpacing.space16),
        child: MeoulIcon(
          error ? MeoulIcons.inputAlert : MeoulIcons.check,
          size: 20,
          color: error
              ? context.colors.feedbackDanger
              : context.colors.feedbackSuccess,
        ),
      );
    }
    if (!focused || !enabled) {
      return const SizedBox(width: MeoulSpacing.space16);
    }
    return Padding(
      padding: const EdgeInsets.only(right: MeoulSpacing.space4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (maxLength != null)
            Text(
              '${text.characters.length}/$maxLength',
              style: MeoulTypography.captionRegular.copyWith(
                color: ColorTokens.neutral500,
              ),
            ),
          if (text.isNotEmpty)
            FieldClearButton(controller: controller, onChanged: onChanged)
          else
            const SizedBox(width: MeoulSpacing.space12),
        ],
      ),
    );
  }
}
