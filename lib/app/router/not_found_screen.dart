import 'package:flutter/material.dart';
import 'package:meoul/app/router/app_routes.dart';
import 'package:meoul/design_system/design_system.dart';

class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: MeoulSpacing.space16,
          children: [
            Text(
              '화면을 찾을 수 없어요',
              style: MeoulTypography.subtitle.copyWith(
                color: context.colors.textPrimary,
              ),
            ),
            MeoulButton(
              label: '홈으로 가기',
              size: MeoulButtonSize.medium,
              onPressed: () => const HomeRoute().go(context),
            ),
          ],
        ),
      ),
    );
  }
}
