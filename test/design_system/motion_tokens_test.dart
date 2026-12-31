import 'package:flutter/animation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/design_system/design_system.dart';

void main() {
  group('MeoulMotion', () {
    test('공통 전환의 재생 시간을 밀리초 단위로 제공한다', () {
      expect(MeoulMotion.duration200, const Duration(milliseconds: 200));
      expect(MeoulMotion.duration250, const Duration(milliseconds: 250));
      expect(MeoulMotion.duration300, const Duration(milliseconds: 300));
    });

    test('Ease out과 Ease in and out을 Flutter 곡선에 연결한다', () {
      expect(MeoulMotion.easeOut, Curves.easeOut);
      expect(MeoulMotion.easeInOut, Curves.easeInOut);
    });
  });
}
