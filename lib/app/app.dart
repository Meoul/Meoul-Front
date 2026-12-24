import 'package:flutter/material.dart';
import 'package:meoul/design_system/design_system.dart';

class MeoulApp extends StatelessWidget {
  const MeoulApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '머울',
      debugShowCheckedModeBanner: false,
      theme: MeoulTheme.light,
      darkTheme: MeoulTheme.dark,
      home: const Scaffold(body: Center(child: Text('MEOUL'))),
    );
  }
}
