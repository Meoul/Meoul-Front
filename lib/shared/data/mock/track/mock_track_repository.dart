import 'package:meoul/core/error/error.dart';
import 'package:meoul/shared/entity/entity.dart';
import 'package:meoul/shared/repository/repository.dart';

final class MockTrackRepository implements TrackRepository {
  MockTrackRepository({
    Iterable<Track> tracks = _defaultTracks,
    this.delay = const Duration(milliseconds: 300),
    this.failure,
  }) : _tracks = List.unmodifiable(tracks);

  final List<Track> _tracks;
  final Duration delay;
  final Failure? failure;

  @override
  Future<List<Track>> search(String query) async {
    final keyword = query.trim().toLowerCase();
    if (keyword.isEmpty) return const [];

    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (failure case final error?) throw error;

    return List.unmodifiable(
      _tracks.where(
        (track) =>
            track.title.toLowerCase().contains(keyword) ||
            track.artist.toLowerCase().contains(keyword),
      ),
    );
  }

  static const _defaultTracks = [
    Track(id: 'track-1', title: '한강의 밤', artist: '여울'),
    Track(id: 'track-2', title: 'Blue Hour', artist: 'Miro'),
    Track(id: 'track-3', title: '밤 산책', artist: 'Miro'),
  ];
}
