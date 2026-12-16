import 'package:flutter/material.dart';

class MeoulApp extends StatelessWidget {
  const MeoulApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: '머울',
      debugShowCheckedModeBanner: false,
      home: Scaffold(body: Center(child: Text('MEOUL'))),
    );
  }
}
