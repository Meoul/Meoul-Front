import 'package:flutter/material.dart';
import 'package:meoul/app/router/app_router.dart';
import 'package:meoul/design_system/design_system.dart';

class MeoulApp extends StatefulWidget {
  const MeoulApp({super.key});

  @override
  State<MeoulApp> createState() => _MeoulAppState();
}

class _MeoulAppState extends State<MeoulApp> {
  final _router = createAppRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: '머울',
      debugShowCheckedModeBanner: false,
      theme: MeoulTheme.light,
      darkTheme: MeoulTheme.dark,
      routerConfig: _router,
      builder: (_, child) => MeoulSystemUi(child: child!),
    );
  }
}
