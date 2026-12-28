import 'package:flutter/material.dart';
import 'package:meoul/design_system/component/icon/meoul_icon.dart';
import 'package:meoul/design_system/component/icon/meoul_icons.dart';
import 'package:meoul/design_system/component/input/field.dart';
import 'package:meoul/design_system/theme/extension/theme_context.dart';
import 'package:meoul/design_system/theme/token/layout_tokens.dart';
import 'package:meoul/design_system/theme/token/radius_tokens.dart';
import 'package:meoul/design_system/theme/token/spacing_tokens.dart';
import 'package:meoul/design_system/theme/token/typography_tokens.dart';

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
    final (message, messageColor, icon) = switch ((errorText, successText)) {
      (final String error, _) => (
        error,
        colors.feedbackDanger,
        MeoulIcons.inputAlert,
      ),
      (_, final String success) => (
        success,
        colors.feedbackSuccess,
        MeoulIcons.check,
      ),
      _ => (helperText, colors.contentMuted, null),
    };
    final suffix = icon == null
        ? _EditingSuffix(
            controller: controller,
            enabled: enabled,
            maxLength: maxLength,
            onChanged: onChanged,
          )
        : Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: MeoulSpacing.space16,
            ),
            child: MeoulIcon(
              icon,
              size: MeoulLayout.fieldIconSize,
              color: messageColor,
            ),
          );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: MeoulSpacing.space8,
      children: [
        FieldLabel(
          label: label,
          child: Focus(canRequestFocus: false, child: _input(context, suffix)),
        ),
        if (message != null)
          Semantics(
            liveRegion: true,
            child: Text(
              message,
              style: MeoulTypography.microMedium.copyWith(color: messageColor),
            ),
          ),
      ],
    );
  }

  TextField _input(BuildContext context, Widget suffix) {
    final colors = context.colors;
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
      cursorHeight: MeoulLayout.inputCursorHeight,
      cursorWidth: MeoulLayout.inputCursorWidth,
      decoration: _decoration(context, suffix),
    );
  }

  InputDecoration _decoration(BuildContext context, Widget suffix) {
    final colors = context.colors;
    final invalid = errorText != null;
    final border = OutlineInputBorder(
      gapPadding: MeoulSpacing.space0,
      borderRadius: BorderRadius.circular(MeoulRadius.lg),
      borderSide: invalid
          ? BorderSide(
              color: colors.feedbackDanger,
              width: MeoulLayout.inputErrorBorderWidth,
            )
          : BorderSide(color: colors.borderDefault),
    );
    return InputDecoration(
      isDense: true,
      filled: true,
      fillColor: colors.bgSurface,
      contentPadding: const EdgeInsets.only(left: MeoulSpacing.space20),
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
                width: MeoulLayout.inputFocusedBorderWidth,
              ),
            ),
      suffixIconConstraints: fieldIconConstraints,
      suffixIcon: Center(widthFactor: 1, heightFactor: 1, child: suffix),
    );
  }
}

class _EditingSuffix extends StatelessWidget {
  const _EditingSuffix({
    required this.controller,
    required this.enabled,
    required this.maxLength,
    required this.onChanged,
  });

  final TextEditingController controller;
  final bool enabled;
  final int? maxLength;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    if (!enabled || !Focus.of(context).hasFocus) {
      return const SizedBox(width: MeoulSpacing.space16);
    }
    return Padding(
      padding: const EdgeInsets.only(right: MeoulSpacing.space4),
      child: ValueListenableBuilder(
        valueListenable: controller,
        builder: (context, value, _) {
          final text = value.text;
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (maxLength != null)
                Text(
                  '${text.characters.length}/$maxLength',
                  style: MeoulTypography.captionRegular.copyWith(
                    color: context.colors.contentMuted,
                  ),
                ),
              if (text.isNotEmpty)
                FieldClearButton(controller: controller, onChanged: onChanged)
              else
                const SizedBox(width: MeoulSpacing.space12),
            ],
          );
        },
      ),
    );
  }
}
