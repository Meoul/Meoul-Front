import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/app/di/di.dart';
import 'package:meoul/core/config/config.dart';
import 'package:meoul/core/error/error.dart';
import 'package:meoul/core/network/network.dart';
import 'package:meoul/core/storage/storage.dart';

void main() {
  group('공통 인프라 Provider', () {
    final env = Env(useMock: 'false', apiBaseUrl: 'https://example.test/v1');

    ProviderContainer createContainer() => ProviderContainer.test(
      overrides: buildAppOverrides(env: env, appVersion: '1.2.3'),
    );

    test('앱 시작 시 전달한 환경 설정과 버전을 제공한다', () {
      final container = createContainer();

      expect(container.read(envProvider), same(env));
      expect(container.read(appVersionProvider), '1.2.3');
    });

    test('일반·보안 저장소를 최초 접근 시 생성하고 재사용한다', () async {
      final container = createContainer();
      expect(container.read(localStorageProvider.exists), isFalse);
      expect(container.read(secureStorageProvider.exists), isFalse);

      final local = container.read(localStorageProvider);
      final secure = container.read(secureStorageProvider);
      expect(local, isA<SharedPreferencesAdapter>());
      expect(secure, isA<FlutterSecureStorageAdapter>());

      await container.pump();
      expect(container.read(localStorageProvider), same(local));
      expect(container.read(secureStorageProvider), same(secure));
    });

    test('클라이언트가 주입된 서버 주소를 사용하고 컨테이너와 함께 종료된다', () async {
      final container = createContainer();
      final http = _TestHttpClient();

      await HttpOverrides.runZoned(() async {
        final client = container.read(apiClientProvider);
        expect(client, isA<DioAdapter>());
        await expectLater(
          client.request(HttpMethod.get, '/test'),
          throwsA(isA<NetworkFailure>()),
        );
        expect(http.url, Uri.parse('https://example.test/v1/test'));
        expect(container.read(apiClientProvider), same(client));
      }, createHttpClient: (_) => http);

      expect(http.closed, isFalse);
      container.dispose();
      expect(http.closed, isTrue);
    });
  });
}

final class _TestHttpClient extends Fake implements HttpClient {
  late Uri url;
  bool closed = false;

  @override
  Duration? connectionTimeout;

  @override
  Duration idleTimeout = Duration.zero;

  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) async {
    this.url = url;
    throw const SocketException('offline');
  }

  @override
  void close({bool force = false}) => closed = true;
}
