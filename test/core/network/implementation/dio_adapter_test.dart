import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/core/config/config.dart';
import 'package:meoul/core/error/error.dart';
import 'package:meoul/core/network/network.dart';

void main() {
  group('DioAdapter', () {
    late _Transport transport;
    late ApiClient client;

    setUp(() {
      transport = _Transport();
      client = DioAdapter(
        env: Env(useMock: 'false', apiBaseUrl: 'https://example.com/api/'),
        appVersion: '1.2.3',
        httpClientAdapter: transport,
        interceptors: [
          InterceptorsWrapper(
            onRequest: (options, handler) {
              options.headers['X-Test'] = options.headers['X-App-Version'];
              handler.next(options);
            },
          ),
        ],
      );
      addTearDown(client.close);
    });

    test('기본 주소에 경로와 한글 쿼리를 결합하고 JSON 응답을 반환한다', () async {
      const query = '설렘 & 여운+';
      final data = {
        'items': [
          {'id': '42', 'title': '설렘'},
        ],
        'next': null,
      };
      transport.response = _json(data);

      final result = await client.request(
        HttpMethod.get,
        '/tracks',
        queryParameters: {'q': query},
      );

      final request = transport.request;
      expect(request.method, 'GET');
      expect(request.uri.origin, 'https://example.com');
      expect(request.uri.path, '/api/tracks');
      expect(request.uri.queryParameters, {'q': query});
      expect(transport.body, isNull);
      expect(result, data);
    });

    test('타임아웃과 공통 헤더를 적용한 뒤 추가 인터셉터를 실행한다', () async {
      await client.request(
        HttpMethod.get,
        'me',
        headers: {'X-Request-Id': 'test'},
      );

      final request = transport.request;
      expect(request.uri.path, '/api/me');
      expect(request.connectTimeout, const Duration(seconds: 10));
      expect(request.sendTimeout, const Duration(seconds: 10));
      expect(request.receiveTimeout, const Duration(seconds: 15));
      expect(request.headers[Headers.acceptHeader], Headers.jsonContentType);
      expect(request.headers['X-App-Version'], '1.2.3');
      expect(request.headers['X-Request-Id'], 'test');
      expect(request.headers['X-Test'], '1.2.3');
    });

    for (final method in [
      HttpMethod.post,
      HttpMethod.put,
      HttpMethod.patch,
      HttpMethod.delete,
    ]) {
      test('${method.name} 요청의 JSON 본문을 UTF-8로 전송한다', () async {
        const data = {'name': '머울', 'value': null};
        await client.request(method, '/resource', body: data);

        expect(transport.request.method, method.name.toUpperCase());
        expect(transport.request.contentType, Headers.jsonContentType);
        expect(jsonDecode(transport.body!), data);
      });
    }

    test('204 응답에 본문이 없어도 성공한다', () async {
      transport.response = ResponseBody.fromString('', 204);
      expect(await client.request(HttpMethod.post, '/auth/logout'), isNull);
    });

    test('200 응답의 JSON null을 그대로 반환한다', () async {
      transport.response = _json(null);
      expect(await client.request(HttpMethod.get, '/consents/latest'), isNull);
    });

    test('401은 인증 처리나 재시도 없이 전달한다', () async {
      transport.response = _json({
        'code': 'unauthorized',
        'message': '로그인이 필요해요',
      }, status: 401);

      await expectLater(
        client.request(HttpMethod.get, '/me'),
        throwsA(isA<UnauthorizedFailure>()),
      );
      expect(transport.calls, 1);
    });

    test('서버의 규칙 위반 코드와 안내 문구를 보존한다', () async {
      transport.response = _json({
        'code': 'candy_short',
        'message': '별사탕 2개가 부족해요',
      }, status: 422);

      await expectLater(
        client.request(HttpMethod.post, '/pins'),
        throwsA(
          isA<RuleFailure>()
              .having((e) => e.statusCode, 'statusCode', 422)
              .having((e) => e.code, 'code', 'candy_short')
              .having((e) => e.message, 'message', '별사탕 2개가 부족해요'),
        ),
      );
    });

    test('오류 본문이 잘못된 JSON이어도 서버 상태 코드를 유지한다', () async {
      transport.response = _malformedJson(502);

      await expectLater(
        client.request(HttpMethod.get, '/me'),
        throwsA(
          isA<ServerFailure>().having((e) => e.statusCode, 'statusCode', 502),
        ),
      );
    });

    test('성공 응답의 잘못된 JSON을 빈 본문으로 처리하지 않는다', () async {
      transport.response = _malformedJson(200);
      await expectLater(
        client.request(HttpMethod.get, '/me'),
        throwsA(isA<UnknownFailure>()),
      );
    });

    test('연결 예외가 Dio 타입으로 노출되지 않는다', () async {
      transport.disconnected = true;
      await expectLater(
        client.request(HttpMethod.get, '/me'),
        throwsA(isA<NetworkFailure>()),
      );
    });

    group('응답 본문 수신 실패', () {
      const closed = HttpException('Connection closed while receiving data');
      final timeout = DioException.receiveTimeout(
        requestOptions: RequestOptions(),
        timeout: const Duration(seconds: 15),
      );
      final cancelled = DioException.requestCancelled(
        requestOptions: RequestOptions(),
        reason: null,
      );

      for (final (status, reason, cause, failure) in [
        (401, '연결 중단', closed, isA<UnauthorizedFailure>()),
        (401, '시간 초과', timeout, isA<UnauthorizedFailure>()),
        (
          503,
          '소켓 오류',
          const SocketException('Connection reset'),
          isA<ServerFailure>(),
        ),
      ]) {
        test('$status 응답은 $reason 시 상태와 기본 안내 문구를 유지한다', () async {
          transport.response = _interruptedJson(status, cause);

          await expectLater(
            client.request(HttpMethod.get, '/me'),
            throwsA(
              failure
                  .having((e) => e.statusCode, 'statusCode', status)
                  .having((e) => e.code, 'code', isNull)
                  .having((e) => e.message, 'message', '요청을 처리하지 못했어요.'),
            ),
          );
          expect(transport.calls, 1);
        });
      }

      for (final (status, reason, cause, failure) in [
        (200, '연결 중단', closed, isA<NetworkFailure>()),
        (200, '시간 초과', timeout, isA<TimeoutFailure>()),
        (401, '사용자 취소', cancelled, isA<CancelledFailure>()),
      ]) {
        test('$status 응답 수신 중 $reason 예외를 그대로 전달한다', () async {
          transport.response = _interruptedJson(status, cause);

          await expectLater(
            client.request(HttpMethod.get, '/me'),
            throwsA(failure),
          );
          expect(transport.calls, 1);
        });
      }
    });

    test('유효하지 않은 경로와 다른 서버로 향하는 요청은 전송하지 않는다', () async {
      for (final path in [
        '',
        ' ',
        '/me#fragment',
        'https://other.example/me',
        '//other.example',
      ]) {
        await expectLater(
          client.request(HttpMethod.get, path),
          throwsArgumentError,
        );
      }
      expect(transport.calls, 0);
    });

    test('클라이언트 종료 시 통신 자원을 해제한다', () {
      client.close();
      expect(transport.closed, isTrue);
    });
  });
}

ResponseBody _interruptedJson(int status, Exception cause) {
  Stream<Uint8List> body() async* {
    yield utf8.encode('{"code":');
    throw cause;
  }

  return ResponseBody(
    body(),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

ResponseBody _json(Object? data, {int status = 200}) {
  return _jsonBody(jsonEncode(data), status);
}

ResponseBody _malformedJson(int status) =>
    _jsonBody('<html>error</html>', status);

ResponseBody _jsonBody(String body, int status) => ResponseBody.fromString(
  body,
  status,
  headers: {
    Headers.contentTypeHeader: ['application/json; charset=utf-8'],
  },
);

final class _Transport implements HttpClientAdapter {
  late RequestOptions request;
  String? body;
  int calls = 0;
  bool closed = false;
  bool disconnected = false;
  ResponseBody response = _json({});

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    calls++;
    request = options;
    if (disconnected) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'offline',
      );
    }
    if (requestStream != null) {
      body = await utf8.decoder.bind(requestStream).join();
    }
    return response;
  }

  @override
  void close({bool force = false}) => closed = true;
}
