import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// OS 상태바의 아이콘 밝기를 지정하며 자체 여백은 추가하지 않는다.
/// [MaterialApp.builder]에서 테마에 맞는 기본값을 적용한다.
///
/// 상태바 뒤의 배경이 테마와 다를 때만 [statusBarBackgroundBrightness]를 지정한다.
/// `MeoulNavBar`가 있으면 상단 바에 지정하고, 없으면 이 위젯으로 [Scaffold]를 감싼다.
///
/// 배경은 화면 끝까지 그리고 본문의 조작 영역에 [SafeArea]를 한 번 적용한다.
/// [Scaffold.appBar]에 놓인 `MeoulNavBar`가 상단 여백을 처리한다.
/// 하단 탭 바가 없으면 기기 여백만 남는다. [Scaffold.extendBody]를 쓰는 탭 셸은
/// `MeoulBottomTabBar` 높이에 기기 여백이 포함되므로 별도 높이를 더하지 않는다.
class MeoulSystemUi extends StatelessWidget {
  const MeoulSystemUi({
    super.key,
    this.statusBarBackgroundBrightness,
    required this.child,
  });

  /// 상태바 뒤의 실제 배경 밝기. 생략하면 현재 테마를 따른다.
  final Brightness? statusBarBackgroundBrightness;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final background =
        statusBarBackgroundBrightness ?? Theme.of(context).brightness;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        // iOS는 배경 밝기, Android는 아이콘 밝기를 사용한다.
        statusBarBrightness: background,
        statusBarIconBrightness: background == Brightness.dark
            ? Brightness.light
            : Brightness.dark,
      ),
      child: child,
    );
  }
}
