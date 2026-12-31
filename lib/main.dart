import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meoul/app/app.dart';
import 'package:meoul/app/bootstrap.dart';
import 'package:meoul/app/di/di.dart';
import 'package:meoul/design_system/design_system.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final config = await loadAppConfig();
    runApp(
      ProviderScope(
        overrides: buildAppOverrides(
          env: config.env,
          appVersion: config.appVersion,
        ),
        child: const MeoulApp(),
      ),
    );
  } on AppStartupException catch (error, stackTrace) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error.cause,
        stack: stackTrace,
        context: ErrorDescription(error.message),
      ),
    );
    runApp(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: MeoulTheme.light,
        darkTheme: MeoulTheme.dark,
        home: Scaffold(
          body: SafeArea(child: Center(child: Text(error.message))),
        ),
      ),
    );
  }
}
