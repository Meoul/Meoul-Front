import 'package:flutter/material.dart';
import 'package:meoul/design_system/design_system.dart';

import '../fixture.dart';
import 'golden_helper.dart';

const navBarSample = GoldenSample('nav_bar', _navBar);

Widget _navBar() {
  return const Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      MeoulNavBar(title: '남길 노래 고르기', onLeadingPressed: noop),
      MeoulNavBar(title: '보관함'),
      MeoulNavBar(onLeadingPressed: noop),
      MeoulNavBar.wordmark(onLeadingPressed: noop),
      MeoulNavBar.wordmark(
        leadingIcon: MeoulIcons.close,
        onLeadingPressed: noop,
      ),
      MeoulNavBar.wordmark(),
    ],
  );
}
