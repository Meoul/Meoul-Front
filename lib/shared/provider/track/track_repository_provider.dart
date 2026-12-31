import 'package:meoul/shared/repository/repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'track_repository_provider.g.dart';

@Riverpod(keepAlive: true)
TrackRepository trackRepository(Ref ref) =>
    throw StateError('TrackRepository 구현체가 등록되지 않았습니다.');
