import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meoul/design_system/design_system.dart';
import 'package:meoul/shared/entity/entity.dart';
import 'package:meoul/shared/provider/provider.dart';

/// 로그인 화면(A2)이 만들어지기 전 임시 화면
class PlaceholderLoginScreen extends ConsumerWidget {
  const PlaceholderLoginScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Center(
        child: MeoulButton(
          label: '임시 로그인',
          size: MeoulButtonSize.large,
          onPressed: () => ref
              .read(sessionProvider.notifier)
              .signIn(
                const SocialCredential(
                  provider: SocialProvider.kakao,
                  token: 'mock-social-token',
                ),
              ),
        ),
      ),
    );
  }
}
