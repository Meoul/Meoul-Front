abstract final class MeoulLayout {
  static const double verticalGridStep = 4;
  static const double screenPadding = 20;

  static const double navBarHeight = 56;
  static const double tabBarHeight = 64;
  static const double tabBarHorizontalMargin = 20;
  static const double tabBarItemHeight = 48;
  static const double bottomButtonHeight = 56;

  // Figma의 하단 여백 42와 38에는 홈 인디케이터 34가 포함돼 있어 SafeArea 안쪽 간격만 둔다.
  static const double tabBarSafeAreaGap = 8;
  static const double bottomButtonSafeAreaGap = 4;

  static const double inputHeight = 56;
  static const double minTouchTarget = 44;
  static const double iconButtonIconSize = 24;

  static const double trackRowHeight = 78;
  static const double albumCoverSize = 52;
  static const double trackRowGap = 8;
}
