import 'dart:io';

import 'package:dio/io.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/core/config/config.dart';
import 'package:meoul/core/error/error.dart';
import 'package:meoul/core/network/network.dart';

void main() {
  group('DioAdapter TLS 오류', () {
    const verificationError =
        'CERTIFICATE_VERIFY_FAILED: self signed certificate';

    for (final (scenario, cause, failure) in [
      (
        'OS 오류에만 인증서 검증 실패 사유가 있다',
        const HandshakeException(
          'Handshake error in client',
          OSError(verificationError),
        ),
        isA<CertificateFailure>(),
      ),
      (
        '핸드셰이크 예외 메시지에 인증서 검증 실패 사유가 있다',
        const HandshakeException(verificationError),
        isA<CertificateFailure>(),
      ),
      (
        '인증서와 무관한 핸드셰이크 오류는 기존 분류를 유지한다',
        const HandshakeException('Connection terminated during handshake'),
        isA<UnknownFailure>(),
      ),
      (
        '다른 예외에 같은 문구가 있어도 인증서 오류로 분류하지 않는다',
        const FormatException(verificationError),
        isA<UnknownFailure>(),
      ),
    ]) {
      test(scenario, () async {
        final client = DioAdapter(
          env: Env(useMock: 'false', apiBaseUrl: 'https://example.com'),
          appVersion: '1.2.3',
          httpClientAdapter: IOHttpClientAdapter(
            createHttpClient: () => _FailingHttpClient(cause),
          ),
        );
        addTearDown(client.close);

        await expectLater(
          client.request(HttpMethod.get, '/me'),
          throwsA(
            failure.having(
              (e) => e.message,
              'message',
              isNot(contains(verificationError)),
            ),
          ),
        );
      });
    }
  });
}

// Dio가 실제 연결 예외를 감싸는 경로를 검증하기 위해 openUrl에서 실패시킨다.
final class _FailingHttpClient extends Fake implements HttpClient {
  _FailingHttpClient(this.cause);

  final Exception cause;

  @override
  Duration? connectionTimeout;

  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) async =>
      throw cause;

  @override
  void close({bool force = false}) {}
}
