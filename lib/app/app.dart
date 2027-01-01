import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meoul/app/router/app_router.dart';
import 'package:meoul/design_system/design_system.dart';

class MeoulApp extends ConsumerWidget {
  const MeoulApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: '머울',
      debugShowCheckedModeBanner: false,
      theme: MeoulTheme.light,
      darkTheme: MeoulTheme.dark,
      routerConfig: ref.watch(appRouterProvider),
      builder: (_, child) => MeoulSystemUi(child: child!),
    );
  }
}
