import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/core/error/error.dart';
import 'package:meoul/shared/data/mock/mock.dart';
import 'package:meoul/shared/entity/entity.dart';

void main() {
  group('MockTrackRepository', () {
    const first = Track(id: '1', title: 'Blue Night', artist: '여울');
    const second = Track(id: '2', title: '산책', artist: 'Blue River');
    const third = Track(id: '3', title: '밤바다', artist: '여울');
    final repository = MockTrackRepository(
      tracks: const [first, second, third],
      delay: Duration.zero,
    );

    test('곡명과 아티스트를 대소문자와 앞뒤 공백에 관계없이 검색한다', () async {
      expect(await repository.search('  bLuE '), [first, second]);
      expect(await repository.search('여울'), [first, third]);
      expect(await repository.search('바다'), [third]);
    });

    test('공백뿐인 검색어나 일치하는 곡이 없으면 빈 목록을 반환한다', () async {
      expect(await repository.search('   '), isEmpty);
      expect(await repository.search('새벽'), isEmpty);
    });

    test('주입한 곡 목록이나 이전 검색 결과로 원본이 변경되지 않는다', () async {
      final tracks = [first];
      final mock = MockTrackRepository(tracks: tracks, delay: Duration.zero);
      tracks.clear();

      final result = await mock.search('여울');
      expect(result, [first]);
      expect(result.clear, throwsUnsupportedError);
      expect(await mock.search('여울'), [first]);
    });

    test('실패를 설정하면 지정한 Failure를 전달한다', () async {
      const failure = TimeoutFailure();
      final mock = MockTrackRepository(delay: Duration.zero, failure: failure);
      await expectLater(mock.search('산책'), throwsA(same(failure)));
    });
  });
}
