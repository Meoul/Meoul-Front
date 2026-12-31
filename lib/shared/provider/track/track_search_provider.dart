import 'package:meoul/shared/entity/entity.dart';
import 'package:meoul/shared/provider/track/track_repository_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'track_search_provider.g.dart';

// 검색 실패 시 Riverpod의 자동 재시도를 비활성화한다.
Duration? _noRetry(int retryCount, Object error) => null;

@Riverpod(retry: _noRetry)
Future<List<Track>> trackSearch(Ref ref, String query) =>
    ref.watch(trackRepositoryProvider).search(query);
