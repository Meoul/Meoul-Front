import 'package:meoul/shared/entity/entity.dart';

abstract interface class TrackRepository {
  /// 곡명 또는 아티스트로 검색한다. 검색어가 비었거나 일치하는 곡이 없으면 빈 목록을 반환한다.
  Future<List<Track>> search(String query);
}
