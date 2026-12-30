import 'package:flutter/material.dart';
import 'package:meoul/app/router/app_routes.dart';
import 'package:meoul/design_system/design_system.dart';

class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    void goHome() => const HomeRoute().go(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) goHome();
      },
      child: Scaffold(
        appBar: MeoulNavBar(onLeadingPressed: goHome),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '찾을 수 없어요',
                style: MeoulTypography.titleLarge.copyWith(
                  color: context.colors.textPrimary,
                ),
              ),
              const SizedBox(height: MeoulSpacing.space4),
              Text(
                '사라진 울림이거나 주소가 바뀌었어요.',
                style: MeoulTypography.bodyRegular.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
              const SizedBox(height: MeoulSpacing.space24),
              MeoulButton(
                label: '홈으로',
                size: MeoulButtonSize.large,
                onPressed: goHome,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
