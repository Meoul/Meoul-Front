import 'dart:io';

import 'package:dio/dio.dart';
import 'package:meoul/core/error/error.dart';

abstract final class DioFailureMapper {
  static const _fallbackMessage = '요청을 처리하지 못했어요.';

  static Failure map(DioException error) {
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.transformTimeout => const TimeoutFailure(),
      DioExceptionType.connectionError => const NetworkFailure(),
      DioExceptionType.badCertificate => const CertificateFailure(),
      DioExceptionType.cancel => const CancelledFailure(),
      DioExceptionType.badResponse => _fromResponse(error.response),
      DioExceptionType.unknown
          when _isCertificateVerificationFailure(error.error) =>
        const CertificateFailure(),
      DioExceptionType.unknown when _isConnectionLoss(error.error) =>
        const NetworkFailure(),
      DioExceptionType.unknown => const UnknownFailure(_fallbackMessage),
    };
  }

  static bool _isCertificateVerificationFailure(Object? cause) {
    if (cause is! HandshakeException) return false;

    // dart:io에서 인증서 검증 실패 사유가 osError에만 담길 수 있다.
    const marker = 'CERTIFICATE_VERIFY_FAILED';
    return cause.message.contains(marker) ||
        (cause.osError?.message.contains(marker) ?? false);
  }

  static bool _isConnectionLoss(Object? cause) {
    if (cause is SocketException) return true;

    // dart:io는 연결 종료와 잘못된 HTTP 응답에 모두 HttpException을 사용한다.
    return cause is HttpException &&
        (cause.message.startsWith('Connection closed') ||
            cause.message.startsWith('Socket closed'));
  }

  static Failure _fromResponse(Response<Object?>? response) {
    final status = response?.statusCode;
    final data = response?.data;
    final code = data is Map ? data['code'] : null;
    final message = data is Map ? data['message'] : null;

    final create = switch (status) {
      401 => UnauthorizedFailure.new,
      403 => ForbiddenFailure.new,
      404 => NotFoundFailure.new,
      409 => ConflictFailure.new,
      422 => RuleFailure.new,
      426 => UpdateRequiredFailure.new,
      429 => RateLimitFailure.new,
      final int value when value >= 500 && value < 600 => ServerFailure.new,
      _ => UnknownFailure.new,
    };
    return create(
      message is String && message.trim().isNotEmpty
          ? message
          : _fallbackMessage,
      code: code is String ? code : null,
      statusCode: status,
    );
  }
}
