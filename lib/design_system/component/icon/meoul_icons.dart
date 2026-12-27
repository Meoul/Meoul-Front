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
  compactRadioCheck('compact_radio_check', defaultSize: 14),
  copy('copy'),
  disc('disc'),
  download('download'),
  external('external'),
  glassClose('glass_close', defaultSize: 14),
  glassShare('glass_share', defaultSize: 18),
  home('home'),
  inputAlert('input_alert', defaultSize: 20),
  inputSearch('input_search'),
  journey('journey'),
  leave('leave'),
  locate('locate'),
  lock('lock'),
  more('more'),
  music('music'),
  note('note'),
  optionSpark('option_spark', defaultSize: 20),
  optionText('option_text', defaultSize: 20),
  optionVinyl('option_vinyl', defaultSize: 20),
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
  radioCheck('radio_check', defaultSize: 13),
  report('report'),
  search('search'),
  searchClear('search_clear', defaultSize: 20),
  send('send'),
  settings('settings'),
  share('share'),
  sparkle('sparkle'),
  swap('swap'),
  take('take'),
  // 20 크기에서도 선 굵기가 1.8이라 탭 아이콘을 축소한 것과 다르다.
  trackPocket._layered([
    (asset: 'track_pocket_body', left: 2.1, top: 5.2667),
    (asset: 'track_pocket_lid', left: 2.1, top: 1.9333),
    (asset: 'track_pocket_handle', left: 6.7667, top: 8.4333),
  ], defaultSize: 20),
  trash('trash'),
  video('video'),
  warning('warning');

  const MeoulIcons(
    String asset, {
    this.defaultSize = MeoulLayout.iconButtonIconSize,
  }) : assetPath = 'assets/icons/$asset.svg',
       layers = const [];

  // 보관함 도안은 세 벡터로 내려와 원본 좌표를 함께 보관한다.
  const MeoulIcons._layered(
    this.layers, {
    this.defaultSize = MeoulLayout.iconButtonIconSize,
  }) : assetPath = null;

  final String? assetPath;
  final double defaultSize;
  final List<({String asset, double left, double top})> layers;
}
