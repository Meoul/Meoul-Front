import 'package:meoul/app/di/core_providers.dart';
import 'package:meoul/core/config/config.dart';
import 'package:meoul/shared/data/mock/mock.dart';
import 'package:meoul/shared/provider/provider.dart';
import 'package:meoul/shared/repository/repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

List<Override> buildAppOverrides({
  required Env env,
  required String? appVersion,
  TrackRepository? trackRepository,
}) {
  final version = tryParseAppVersion(appVersion);
  final allowMissingVersion = env.useMock && appVersion == null;
  if (version == null && !allowMissingVersion) {
    throw ArgumentError('앱 버전을 확인해 주세요.', 'appVersion');
  }

  return [
    envProvider.overrideWithValue(env),
    if (version != null) appVersionProvider.overrideWithValue(version),
    ..._trackOverrides(useMock: env.useMock, repository: trackRepository),
  ];
}

List<Override> _trackOverrides({
  required bool useMock,
  required TrackRepository? repository,
}) {
  return [
    if (repository != null)
      trackRepositoryProvider.overrideWithValue(repository)
    else if (useMock)
      trackRepositoryProvider.overrideWith((ref) => MockTrackRepository()),
  ];
}
