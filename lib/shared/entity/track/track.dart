import 'package:freezed_annotation/freezed_annotation.dart';

part 'track.freezed.dart';

@freezed
abstract class Track with _$Track {
  const factory Track({
    required String id,
    required String title,
    required String artist,
    String? artworkUrl,
  }) = _Track;
}
