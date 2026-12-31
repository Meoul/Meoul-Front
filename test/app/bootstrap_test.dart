import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderException;
import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/app/bootstrap.dart';
import 'package:meoul/app/di/di.dart';
import 'package:meoul/core/config/config.dart';
import 'package:meoul/shared/data/mock/mock.dart';
import 'package:meoul/shared/provider/provider.dart';

void main() {
  group('loadAppConfig', () {
    test('설치된 앱 버전의 앞뒤 공백을 제거하고 실행 환경과 함께 전달한다', () async {
      for (final mode in ['true', 'false']) {
        final env = Env(useMock: mode);
        final config = await loadAppConfig(
          readEnv: () => env,
          readAppVersion: () async => ' 1.2.3 ',
        );

        expect(config.env, same(env));
        expect(config.appVersion, '1.2.3');
      }
    });

    test('환경 설정이 잘못되면 앱 버전을 조회하거나 Mock으로 전환하지 않는다', () async {
      for (final readEnv in [
        () => Env(useMock: 'invalid'),
        () => Env(useMock: 'true', apiBaseUrl: 'invalid'),
      ]) {
        await expectLater(
          loadAppConfig(
            readEnv: readEnv,
            readAppVersion: () => fail('버전을 조회하면 안 됩니다.'),
          ),
          throwsA(
            isA<AppStartupException>().having(
              (error) => error.cause,
              '환경 설정 오류',
              isA<FormatException>(),
            ),
          ),
        );
      }
    });

    test('실제 모드에서 앱 버전 조회가 실패하면 플랫폼 오류를 보존한다', () async {
      for (final failure in [
        PlatformException(code: 'unavailable'),
        MissingPluginException(),
      ]) {
        await expectLater(
          loadAppConfig(
            readEnv: () => Env(useMock: 'false'),
            readAppVersion: () async => throw failure,
          ),
          throwsA(
            isA<AppStartupException>().having(
              (error) => error.cause,
              '버전 조회 오류',
              same(failure),
            ),
          ),
        );
      }
    });

    test('실제 모드에서 HTTP 헤더에 사용할 수 없는 버전을 거부한다', () async {
      for (final version in ['', '  ', '1.0\r\n2.0']) {
        await expectLater(
          loadAppConfig(
            readEnv: () => Env(useMock: 'false'),
            readAppVersion: () async => version,
          ),
          throwsA(isA<AppStartupException>()),
        );
      }
    });

    test('Mock 모드에서 앱 버전이 비어 있으면 대체 버전을 만들지 않는다', () async {
      final config = await loadAppConfig(
        readEnv: () => Env(useMock: 'true'),
        readAppVersion: () async => '',
      );

      expect(config.env.useMock, isTrue);
      expect(config.appVersion, isNull);
    });

    test('버전 조회에 실패해도 Mock을 사용할 수 있고 API 클라이언트 생성은 차단한다', () async {
      final config = await loadAppConfig(
        readEnv: () => Env(useMock: 'true'),
        readAppVersion: () async => throw MissingPluginException(),
      );
      final container = ProviderContainer.test(
        overrides: buildAppOverrides(
          env: config.env,
          appVersion: config.appVersion,
        ),
      );

      expect(config.appVersion, isNull);
      expect(
        container.read(trackRepositoryProvider),
        isA<MockTrackRepository>(),
      );
      expect(container.read(apiClientProvider.exists), isFalse);
      expect(
        () => container.read(apiClientProvider),
        throwsA(isA<ProviderException>()),
      );
    });
  });
}
