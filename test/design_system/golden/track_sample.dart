import 'package:flutter/material.dart';
import 'package:meoul/design_system/design_system.dart';

import '../fixture.dart';
import 'golden_helper.dart';

const trackSample = GoldenSample('tracks', _tracks);

Widget _tracks() {
  const cover = DecoratedBox(
    decoration: BoxDecoration(gradient: MeoulGradients.emphasis),
  );
  Widget track(
    MeoulTrackRowVariant variant, {
    int? rank,
    bool selected = false,
    bool highlighted = false,
    String title = 'seasons',
    String artist = 'wave to earth',
  }) => MeoulTrackRow(
    variant: variant,
    title: title,
    artist: artist,
    cover: cover,
    selected: selected,
    highlighted: highlighted,
    rank: rank,
    onTap: noop,
  );

  const plain = MeoulTrackRowVariant.plain;
  const outlined = MeoulTrackRowVariant.outlined;
  const compact = MeoulTrackRowVariant.compact;
  return Column(
    mainAxisSize: MainAxisSize.min,
    spacing: MeoulSpacing.space16,
    children: [
      sampleColumn([
        track(outlined, selected: true),
        track(outlined, title: '멈춰있을게 (Picture)', artist: 'homezone'),
        track(outlined, rank: 1, title: 'love.'),
      ], spacing: MeoulLayout.trackRowGap),
      Column(
        mainAxisSize: MainAxisSize.min,
        spacing: MeoulLayout.trackRowGap,
        children: [
          track(plain, selected: true),
          track(plain, title: '멈춰있을게 (Picture)', artist: 'homezone'),
          track(plain, rank: 1, selected: true, title: 'love.'),
          track(plain, rank: 12, title: '이름이 긴 노래의 제목과 부가 설명을 한 줄로 표시'),
        ],
      ),
      sampleColumn([
        track(compact, selected: true),
        track(compact, title: '멈춰있을게 (Picture)', artist: 'homezone'),
        track(compact, rank: 1, title: 'love.'),
      ], spacing: MeoulLayout.compactTrackRowGap),
      sampleColumn([
        track(compact, rank: 1, highlighted: true, title: 'love.'),
        track(compact, rank: 2, title: 'Square', artist: '백예린'),
      ], spacing: MeoulLayout.compactTrackRowGap),
    ],
  );
}
