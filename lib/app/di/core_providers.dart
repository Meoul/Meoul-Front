import 'package:meoul/core/config/config.dart';
import 'package:meoul/core/network/network.dart';
import 'package:meoul/core/storage/storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'core_providers.g.dart';

@Riverpod(keepAlive: true)
Env env(Ref ref) => throw StateError('앱 실행 환경이 주입되지 않았습니다.');

@Riverpod(keepAlive: true)
String appVersion(Ref ref) => throw StateError('앱 버전이 주입되지 않았습니다.');

@Riverpod(keepAlive: true)
ApiClient apiClient(Ref ref) {
  final client = DioAdapter(
    env: ref.watch(envProvider),
    appVersion: ref.watch(appVersionProvider),
  );
  ref.onDispose(client.close);
  return client;
}

@Riverpod(keepAlive: true)
LocalStorage localStorage(Ref ref) => SharedPreferencesAdapter();

@Riverpod(keepAlive: true)
SecureStorage secureStorage(Ref ref) => const FlutterSecureStorageAdapter();
