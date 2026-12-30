import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'golden/button_sample.dart';
import 'golden/chip_sample.dart';
import 'golden/control_sample.dart';
import 'golden/golden_helper.dart';
import 'golden/icon_sample.dart';
import 'golden/input_sample.dart';
import 'golden/nav_bar_sample.dart';
import 'golden/tab_sample.dart';
import 'golden/track_sample.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadGoldenAssets);

  const samples = [
    iconSample,
    buttonSample,
    inputSample,
    controlSample,
    trackSample,
    tabSample,
    navBarSample,
    chipSample,
  ];

  for (final brightness in Brightness.values) {
    for (final sample in samples) {
      testGoldenSample(sample, brightness);
    }
  }
}
