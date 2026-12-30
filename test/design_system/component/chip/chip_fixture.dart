import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/design_system/design_system.dart';

void setUpChipFont() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final loader = FontLoader(MeoulTypography.baseFamily)
      ..addFont(rootBundle.load('assets/fonts/PretendardVariable.ttf'));
    await loader.load();
  });
}
