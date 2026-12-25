import 'package:meoul/design_system/theme/token/layout_tokens.dart';

enum MeoulIcons {
  archive._layered([
    (asset: 'archive_body', left: 2.6, top: 7.3),
    (asset: 'archive_lid', left: 1.9, top: 2.7),
    (asset: 'archive_handle', left: 9.1, top: 11.3),
  ]),
  bell('bell'),
  block('block'),
  camera('camera'),
  check('check'),
  chevronLeft('chevron_left'),
  chevronRight('chevron_right'),
  clock('clock'),
  close('close'),
  coin('coin'),
  copy('copy'),
  disc('disc'),
  download('download'),
  external('external'),
  home('home'),
  journey('journey'),
  leave('leave'),
  locate('locate'),
  lock('lock'),
  more('more'),
  music('music'),
  note('note'),
  pause('pause'),
  pauseFilled('pause_filled', defaultSize: MeoulLayout.minTouchTarget),
  pin('pin'),
  play('play'),
  playFilled('play_filled', defaultSize: MeoulLayout.minTouchTarget),
  plus('plus'),
  pocket._layered([
    (asset: 'pocket_body', left: 2.7, top: 6.5),
    (asset: 'pocket_lid', left: 2.7, top: 2.5),
    (asset: 'pocket_handle', left: 8.3, top: 10.3),
  ]),
  report('report'),
  search('search'),
  send('send'),
  settings('settings'),
  share('share'),
  sparkle('sparkle'),
  swap('swap'),
  take('take'),
  trash('trash'),
  video('video'),
  warning('warning');

  const MeoulIcons(
    String asset, {
    this.defaultSize = MeoulLayout.iconButtonIconSize,
  }) : assetPath = 'assets/icons/$asset.svg',
       layers = const [];

  // 보관함 두 종류는 Figma에서 각각 세 벡터로 내려와 원본 좌표를 함께 보관한다.
  const MeoulIcons._layered(this.layers)
    : assetPath = null,
      defaultSize = MeoulLayout.iconButtonIconSize;

  final String? assetPath;
  final double defaultSize;
  final List<({String asset, double left, double top})> layers;
}
