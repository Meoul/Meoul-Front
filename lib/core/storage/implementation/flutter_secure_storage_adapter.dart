import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:meoul/core/storage/exception/storage_exception.dart';
import 'package:meoul/core/storage/interface/secure_storage.dart';

final class FlutterSecureStorageAdapter implements SecureStorage {
  const FlutterSecureStorageAdapter();

  static const _storage = FlutterSecureStorage(
    // 자동 초기화로 복호화 실패가 값 부재로 바뀌지 않도록 한다.
    aOptions: AndroidOptions(resetOnError: false),
    // 기기가 다시 잠겨도 백그라운드 요청에 필요한 인증 정보를 읽을 수 있어야 한다.
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  @override
  Future<String?> read(String key) =>
      guardStorage(StorageOperation.read, () => _storage.read(key: key));

  @override
  Future<void> write(String key, String value) => guardStorage(
    StorageOperation.write,
    () => _storage.write(key: key, value: value),
  );

  @override
  Future<void> delete(String key) =>
      guardStorage(StorageOperation.delete, () => _storage.delete(key: key));
}
