import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderException;
import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/app/di/di.dart';
import 'package:meoul/core/config/config.dart';
import 'package:meoul/shared/data/mock/mock.dart';
import 'package:meoul/shared/entity/entity.dart';
import 'package:meoul/shared/provider/provider.dart';
import 'package:meoul/shared/repository/repository.dart';

void main() {
  group('buildAppOverrides', () {
    test('직접 전달한 앱 버전의 앞뒤 공백을 제거해 등록한다', () {
      for (final mode in ['true', 'false']) {
        final container = ProviderContainer.test(
          overrides: buildAppOverrides(
            env: Env(useMock: mode),
            appVersion: ' 1.2.3 ',
          ),
        );

        expect(container.read(appVersionProvider), '1.2.3');
      }
    });

    test('두 모드 모두 직접 전달한 앱 버전이 비어 있거나 줄바꿈을 포함하면 즉시 거부한다', () {
      for (final mode in ['true', 'false']) {
        final env = Env(useMock: mode);
        for (final version in [
          '',
          '  ',
          '1.0\r2.0',
          '1.0\n2.0',
          '1.0\r\n2.0',
        ]) {
          expect(
            () => buildAppOverrides(env: env, appVersion: version),
            throwsArgumentError,
          );
        }
      }
    });

    test('Mock 모드에서는 네트워크 클라이언트를 만들지 않고 기본 Mock을 제공한다', () {
      final container = ProviderContainer.test(
        overrides: buildAppOverrides(
          env: Env(useMock: 'true'),
          appVersion: '1.2.3',
        ),
      );
      expect(
        container.read(trackRepositoryProvider),
        isA<MockTrackRepository>(),
      );
      expect(container.read(apiClientProvider.exists), isFalse);
    });

    test('Mock 모드에서도 주입한 곡 저장소를 기본 Mock보다 우선한다', () async {
      const track = Track(id: 'test', title: '테스트 곡', artist: '테스트 가수');
      final repository = MockTrackRepository(
        tracks: const [track],
        delay: Duration.zero,
      );
      final container = ProviderContainer.test(
        overrides: buildAppOverrides(
          env: Env(useMock: 'true'),
          appVersion: '1.2.3',
          trackRepository: repository,
        ),
      );
      final search = trackSearchProvider(track.title);
      container.listen(search, (_, _) {});

      expect(container.read(trackRepositoryProvider), same(repository));
      expect(await container.read(search.future), [track]);
      expect(container.read(apiClientProvider.exists), isFalse);
    });

    test('Mock 모드에서는 기본 Mock 사용자 저장소를 제공한다', () {
      final container = ProviderContainer.test(
        overrides: buildAppOverrides(
          env: Env(useMock: 'true'),
          appVersion: '1.2.3',
        ),
      );

      expect(container.read(userRepositoryProvider), isA<MockUserRepository>());
    });

    test('Mock을 끄면 앱 버전 없이 의존성을 구성할 수 없다', () {
      expect(
        () => buildAppOverrides(env: Env(useMock: 'false'), appVersion: null),
        throwsArgumentError,
      );
    });

    test('Mock을 끄고 곡 저장소를 등록하지 않으면 접근 시 설정 오류를 알린다', () {
      final env = Env(useMock: 'false');
      final container = ProviderContainer.test(
        overrides: buildAppOverrides(env: env, appVersion: '1.2.3'),
      );

      expect(container.read(envProvider), same(env));
      expect(
        () => container.read(trackRepositoryProvider),
        throwsA(
          isA<ProviderException>().having(
            (error) => error.exception,
            '저장소 설정 오류',
            isA<StateError>(),
          ),
        ),
      );
    });

    test('Mock을 끄고 다른 구현체를 주입해도 같은 검색 Provider를 사용한다', () async {
      final container = ProviderContainer.test(
        overrides: buildAppOverrides(
          env: Env(useMock: 'false'),
          appVersion: '1.2.3',
          trackRepository: _TestTrackRepository(),
        ),
      );
      final search = trackSearchProvider('밤');
      container.listen(search, (_, _) {});

      expect(await container.read(search.future), [
        const Track(id: 'test', title: '밤', artist: '테스트'),
      ]);
    });
  });
}

final class _TestTrackRepository implements TrackRepository {
  @override
  Future<List<Track>> search(String query) async => [
    Track(id: 'test', title: query, artist: '테스트'),
  ];
}
