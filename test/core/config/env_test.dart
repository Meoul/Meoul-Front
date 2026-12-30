import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/core/config/config.dart';

void main() {
  group('Env', () {
    test('예시 파일은 Mock 실행과 머울 API 기본 주소를 사용한다', () {
      final values = jsonDecode(File('env.example.json').readAsStringSync());
      expect(values['USE_MOCK'], 'true');
      expect(values['API_BASE_URL'], 'https://api.meoul.app');
    });

    test('빌드에서 USE_MOCK을 읽고 누락되면 설정 오류를 알린다', () {
      const useMock = String.fromEnvironment('USE_MOCK');
      if (useMock.isEmpty) {
        expect(Env.new, throwsFormatException);
        return;
      }

      expect(Env().useMock, useMock == 'true');
    });

    test('빌드에서 API_BASE_URL을 지정하지 않으면 머울 API 주소를 사용한다', () {
      const url = String.fromEnvironment(
        'API_BASE_URL',
        defaultValue: 'https://api.meoul.app',
      );
      final env = Env(useMock: 'true');
      expect(Uri.parse(env.apiBaseUrl).origin, Uri.parse(url.trim()).origin);
    });

    test('Mock 여부와 관계없이 서버 주소를 지정할 수 있다', () {
      for (final mock in [true, false]) {
        final env = Env(
          useMock: mock.toString(),
          apiBaseUrl: ' http://10.0.2.2:8080/api/ ',
        );
        expect(env.useMock, mock);
        expect(env.apiBaseUrl, 'http://10.0.2.2:8080/api');
      }
    });

    for (final value in ['', '1', 'yes', 'TRUE']) {
      test('USE_MOCK이 "$value"이면 실행 모드를 추측하지 않는다', () {
        expect(() => Env(useMock: value), throwsFormatException);
      });
    }

    for (final url in [
      '',
      '/relative',
      'https://',
      'ftp://example.com',
      '<https://api.meoul.app>',
      'https://invalid host',
      'https://example.com:0',
      'https://example.com:65536',
      'https://user@example.com',
      'https://example.com?query=1',
      'https://example.com#fragment',
    ]) {
      test('API 기본 주소로 "$url"을 거부한다', () {
        expect(
          () => Env(useMock: 'false', apiBaseUrl: url),
          throwsFormatException,
        );
      });
    }
  });
}
