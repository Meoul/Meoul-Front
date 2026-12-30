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
  compactRadioCheck(
    'compact_radio_check',
    defaultSize: MeoulLayout.flatRadioCheckSize,
  ),
  copy('copy'),
  disc('disc'),
  download('download'),
  external('external'),
  glassClose('glass_close', defaultSize: MeoulLayout.glassCloseIconSize),
  glassShare('glass_share', defaultSize: MeoulLayout.glassShareIconSize),
  home('home'),
  inputAlert('input_alert', defaultSize: MeoulLayout.fieldIconSize),
  inputSearch('input_search'),
  journey('journey'),
  leave('leave'),
  locate('locate'),
  lock('lock'),
  more('more'),
  music('music'),
  note('note'),
  optionSpark('option_spark', defaultSize: MeoulLayout.optionChipIconSize),
  optionText('option_text', defaultSize: MeoulLayout.optionChipIconSize),
  optionVinyl('option_vinyl', defaultSize: MeoulLayout.optionChipIconSize),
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
  radioCheck('radio_check', defaultSize: MeoulLayout.radioCheckSize),
  report('report'),
  search('search'),
  searchClear('search_clear', defaultSize: MeoulLayout.fieldIconSize),
  send('send'),
  settings('settings'),
  share('share'),
  sparkle('sparkle'),
  swap('swap'),
  take('take'),
  // 탭 아이콘을 줄이면 선이 가늘어져 곡 목록에는 선 두께가 1.8인 별도 도안을 쓴다.
  trackPocket._layered([
    (asset: 'track_pocket_body', left: 2.1, top: 5.2667),
    (asset: 'track_pocket_lid', left: 2.1, top: 1.9333),
    (asset: 'track_pocket_handle', left: 6.7667, top: 8.4333),
  ], defaultSize: MeoulLayout.trackPocketIconSize),
  trash('trash'),
  video('video'),
  warning('warning');

  const MeoulIcons(
    String asset, {
    this.defaultSize = MeoulLayout.iconButtonIconSize,
  }) : assetPath = 'assets/icons/$asset.svg',
       layers = const [];

  const MeoulIcons._layered(
    this.layers, {
    this.defaultSize = MeoulLayout.iconButtonIconSize,
  }) : assetPath = null;

  final String? assetPath;
  final double defaultSize;
  final List<({String asset, double left, double top})> layers;
}
