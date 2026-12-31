import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/core/network/interceptor/request_headers_interceptor.dart';

void main() {
  group('RequestHeadersInterceptor', () {
    final interceptor = RequestHeadersInterceptor(appVersion: ' 1.2.3 ');

    test('JSON 응답과 앞뒤 공백을 제거한 앱 버전을 지정하고 다음 인터셉터로 전달한다', () {
      final options = RequestOptions();
      final handler = RequestInterceptorHandler();

      interceptor.onRequest(options, handler);

      expect(handler.isCompleted, isTrue);
      expect(options.headers[Headers.acceptHeader], Headers.jsonContentType);
      expect(options.headers['X-App-Version'], '1.2.3');
      expect(options.headers.containsKey('Authorization'), isFalse);
    });

    test('요청별 헤더를 보존하고 앱 버전은 주입받은 값으로 통일한다', () {
      final options = RequestOptions(
        headers: {
          'Accept': 'application/problem+json',
          'Authorization': 'Bearer test',
          'X-App-Version': '0.0.1',
        },
      );

      interceptor.onRequest(options, RequestInterceptorHandler());

      expect(options.headers[Headers.acceptHeader], 'application/problem+json');
      expect(options.headers['Authorization'], 'Bearer test');
      expect(options.headers['X-App-Version'], '1.2.3');
    });

    for (final (reason, version) in [('공백', ' '), ('줄바꿈 포함', '1.0\nother')]) {
      test('유효하지 않은 앱 버전을 거부한다 ($reason)', () {
        expect(
          () => RequestHeadersInterceptor(appVersion: version),
          throwsArgumentError,
        );
      });
    }
  });
}
