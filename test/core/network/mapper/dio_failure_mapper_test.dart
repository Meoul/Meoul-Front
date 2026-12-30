import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/core/error/error.dart';
import 'package:meoul/core/network/mapper/dio_failure_mapper.dart';

void main() {
  group('DioFailureMapper', () {
    group('HTTP 실패', () {
      for (final (status, code, matcher) in [
        (400, 'bad_request', isA<UnknownFailure>()),
        (401, 'unauthorized', isA<UnauthorizedFailure>()),
        (401, 'social_invalid', isA<UnauthorizedFailure>()),
        (403, 'write_banned', isA<ForbiddenFailure>()),
        (404, 'notFound', isA<NotFoundFailure>()),
        (405, 'method_not_allowed', isA<UnknownFailure>()),
        (406, 'not_acceptable', isA<UnknownFailure>()),
        (409, 'pin_taken', isA<ConflictFailure>()),
        (415, 'unsupported_media_type', isA<UnknownFailure>()),
        (422, 'pin_held', isA<RuleFailure>()),
        (422, 'alreadyClaimed', isA<RuleFailure>()),
        (422, 'new_rule', isA<RuleFailure>()),
        (429, 'too_many_requests', isA<RateLimitFailure>()),
        (500, 'server_error', isA<ServerFailure>()),
        (503, 'music_unavailable', isA<ServerFailure>()),
        (503, 'store_unavailable', isA<ServerFailure>()),
      ]) {
        test('$status / $code의 원본 코드와 메시지를 유지한다', () {
          final failure = _mapResponse(status, {
            'code': code,
            'message': '서버 안내 문구',
          });

          expect(failure, matcher);
          expect(failure.statusCode, status);
          expect(failure.code, code);
          expect(failure.message, '서버 안내 문구');
        });
      }

      test('본문이 없는 426도 업데이트가 필요한 상태로 구분한다', () {
        final failure = _mapResponse(426, null);
        expect(failure, isA<UpdateRequiredFailure>());
        expect(failure.statusCode, 426);
        expect(failure.code, isNull);
      });

      test('형식이 다른 응답에서도 상태를 보존하고 본문을 노출하지 않는다', () {
        for (final data in [
          '<html>private</html>',
          ['private'],
          {
            'code': 503,
            'message': ['private'],
          },
        ]) {
          final failure = _mapResponse(502, data);
          expect(failure, isA<ServerFailure>());
          expect(failure.statusCode, 502);
          expect(failure.code, isNull);
          expect(failure.message, isNotEmpty);
          expect(failure.message, isNot(contains('private')));
        }
      });

      test('안내 문구가 공백이어도 서버 코드를 유지한다', () {
        final failure = _mapResponse(422, {
          'code': 'pocket_full',
          'message': ' ',
        });
        expect(failure.code, 'pocket_full');
        expect(failure.message.trim(), isNotEmpty);
      });
    });

    group('연결 중단', () {
      for (final (scenario, cause) in [
        ('소켓 오류', const SocketException('Connection reset by peer')),
        (
          '요청 전송 전',
          const HttpException('Socket closed before request was sent'),
        ),
        (
          '응답 대기 중',
          const HttpException('Connection closed before response was received'),
        ),
      ]) {
        test('Dio가 unknown으로 전달해도 네트워크 오류로 분류한다 ($scenario)', () {
          final failure = DioFailureMapper.map(
            DioException(requestOptions: RequestOptions(), error: cause),
          );
          expect(failure, isA<NetworkFailure>());
          expect(failure.statusCode, isNull);
          expect(failure.code, isNull);
        });
      }

      test('잘못된 HTTP 헤더는 연결 중단으로 분류하지 않는다', () {
        final failure = DioFailureMapper.map(
          DioException(
            requestOptions: RequestOptions(),
            error: const HttpException('Invalid HTTP header'),
          ),
        );
        expect(failure, isA<UnknownFailure>());
      });

      test('소켓 예외가 포함돼도 Dio가 판정한 시간 초과를 유지한다', () {
        final failure = DioFailureMapper.map(
          DioException.connectionTimeout(
            requestOptions: RequestOptions(),
            timeout: const Duration(seconds: 10),
            error: const SocketException('Connection timed out'),
          ),
        );
        expect(failure, isA<TimeoutFailure>());
      });
    });

    group('통신 예외', () {
      for (final (type, matcher) in [
        (DioExceptionType.connectionError, isA<NetworkFailure>()),
        (DioExceptionType.connectionTimeout, isA<TimeoutFailure>()),
        (DioExceptionType.sendTimeout, isA<TimeoutFailure>()),
        (DioExceptionType.receiveTimeout, isA<TimeoutFailure>()),
        (DioExceptionType.transformTimeout, isA<TimeoutFailure>()),
        (DioExceptionType.cancel, isA<CancelledFailure>()),
        (DioExceptionType.badCertificate, isA<CertificateFailure>()),
        (DioExceptionType.unknown, isA<UnknownFailure>()),
      ]) {
        test('${type.name}을 변환하고 요청 정보를 노출하지 않는다', () {
          final failure = DioFailureMapper.map(
            DioException(
              requestOptions: RequestOptions(path: '/private'),
              type: type,
              message: 'private',
            ),
          );
          expect(failure, matcher);
          expect(failure.code, isNull);
          expect(failure.statusCode, isNull);
          expect(failure.message, isNot(contains('private')));
          expect(failure.toString(), isNot(contains('private')));
        });
      }
    });
  });
}

Failure _mapResponse(int status, Object? data) {
  final options = RequestOptions();
  return DioFailureMapper.map(
    DioException.badResponse(
      statusCode: status,
      requestOptions: options,
      response: Response<Object?>(
        requestOptions: options,
        statusCode: status,
        data: data,
      ),
    ),
  );
}
