import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/core/error/error.dart';
import 'package:meoul/shared/data/mock/mock.dart';
import 'package:meoul/shared/entity/entity.dart';
import 'package:meoul/shared/provider/provider.dart';
import 'package:meoul/shared/repository/repository.dart';

void main() {
  group('trackSearchProvider', () {
    const track = Track(id: '1', title: '산책', artist: '여울');

    ProviderContainer createContainer(TrackRepository repository) {
      return ProviderContainer.test(
        overrides: [trackRepositoryProvider.overrideWithValue(repository)],
      );
    }

    test('로딩 후 결과를 반환하고 구독이 끝나면 검색 상태를 해제한다', () async {
      final container = createContainer(
        MockTrackRepository(
          tracks: const [track],
          delay: const Duration(milliseconds: 10),
        ),
      );
      final provider = trackSearchProvider('산책');
      final subscription = container.listen(provider, (_, _) {});

      expect(subscription.read(), isA<AsyncLoading<List<Track>>>());
      expect(await container.read(provider.future), [track]);
      expect(subscription.read().requireValue, [track]);

      subscription.close();
      await container.pump();
      expect(container.read(provider.exists), isFalse);
    });

    test('검색어별로 상태를 분리하고 빈 결과도 성공으로 처리한다', () async {
      final container = createContainer(
        MockTrackRepository(tracks: const [track], delay: Duration.zero),
      );
      final found = trackSearchProvider('산책');
      final empty = trackSearchProvider('눈');
      final foundState = container.listen(found, (_, _) {});
      final emptyState = container.listen(empty, (_, _) {});

      await Future.wait([
        container.read(found.future),
        container.read(empty.future),
      ]);

      expect(foundState.read().requireValue, [track]);
      expect(emptyState.read().requireValue, isEmpty);
    });

    test('첫 요청이 실패하면 자동 재시도 없이 오류 상태를 전달한다', () async {
      const failure = NetworkFailure();
      final container = createContainer(
        MockTrackRepository(delay: Duration.zero, failure: failure),
      );
      final provider = trackSearchProvider('산책');
      final subscription = container.listen(provider, (_, _) {});

      await expectLater(
        container.read(provider.future),
        throwsA(same(failure)),
      );
      expect(subscription.read().error, same(failure));
      expect(subscription.read().retrying, isFalse);
    });
  });
}
