import 'package:flutter/animation.dart';

/// 여러 화면에서 재사용하는 전환 값. 화면 고유의 연출은 해당 기능에서 정의한다.
abstract final class MeoulMotion {
  static const duration200 = Duration(milliseconds: 200);
  static const duration250 = Duration(milliseconds: 250);
  static const duration300 = Duration(milliseconds: 300);

  static const Curve easeOut = Curves.easeOut;
  static const Curve easeInOut = Curves.easeInOut;
}
