import 'dart:developer' as developer;

import 'package:meoul/core/config/config.dart';
import 'package:package_info_plus/package_info_plus.dart';

final class AppStartupException implements Exception {
  const AppStartupException.environment(this.cause)
    : message = '앱 실행 설정이 올바르지 않습니다.';

  const AppStartupException.appVersion(this.cause)
    : message = '앱 버전을 확인할 수 없습니다.';

  final String message;
  final Object cause;
}

Future<({Env env, String? appVersion})> loadAppConfig({
  Env Function() readEnv = Env.new,
  Future<String> Function() readAppVersion = _readAppVersion,
}) async {
  final Env env;
  try {
    env = readEnv();
  } on FormatException catch (error, stackTrace) {
    Error.throwWithStackTrace(
      AppStartupException.environment(error),
      stackTrace,
    );
  }

  try {
    final version = tryParseAppVersion(await readAppVersion());
    if (version == null) {
      throw const FormatException('앱 버전이 올바르지 않습니다.');
    }
    return (env: env, appVersion: version);
  } on Exception catch (error, stackTrace) {
    if (!env.useMock) {
      Error.throwWithStackTrace(
        AppStartupException.appVersion(error),
        stackTrace,
      );
    }
    developer.log(
      '앱 버전을 확인할 수 없어 API 클라이언트 없이 Mock 모드로 실행합니다.',
      name: 'app.bootstrap',
      error: error,
      stackTrace: stackTrace,
    );
    return (env: env, appVersion: null);
  }
}

Future<String> _readAppVersion() async =>
    (await PackageInfo.fromPlatform()).version;
