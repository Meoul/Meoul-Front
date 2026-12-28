import 'package:flutter/material.dart';
import 'package:meoul/design_system/component/button/meoul_icon_button.dart';
import 'package:meoul/design_system/component/icon/meoul_icons.dart';
import 'package:meoul/design_system/theme/extension/theme_context.dart';
import 'package:meoul/design_system/theme/token/layout_tokens.dart';
import 'package:meoul/design_system/theme/token/spacing_tokens.dart';
import 'package:meoul/design_system/theme/token/typography_tokens.dart';

class FieldLabel extends StatelessWidget {
  const FieldLabel({super.key, required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: MeoulSpacing.space8,
      children: [
        ExcludeSemantics(
          child: Text(
            label,
            style: MeoulTypography.bodyMedium.copyWith(
              color: context.colors.textPrimary,
            ),
          ),
        ),
        Semantics(label: label, child: child),
      ],
    );
  }
}

class FieldClearButton extends StatelessWidget {
  const FieldClearButton({
    super.key,
    required this.controller,
    required this.onChanged,
    this.icon = MeoulIcons.close,
    this.color,
  });

  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  final MeoulIcons icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return MeoulIconButton(
      icon: icon,
      iconSize: MeoulLayout.fieldIconSize,
      label: '입력 지우기',
      color: color ?? context.colors.textDisabled,
      onPressed: () {
        controller.clear();
        // 컨트롤러를 직접 변경하면 TextField.onChanged는 호출되지 않는다.
        onChanged?.call('');
      },
    );
  }
}

const fieldIconConstraints = BoxConstraints(minHeight: MeoulLayout.inputHeight);
