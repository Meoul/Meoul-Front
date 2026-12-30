/// 민감한 문자열을 저장한다. 키가 없으면 null을 반환하고,
/// 저장소에 접근할 수 없으면 StorageException을 던진다.
abstract interface class SecureStorage {
  Future<String?> read(String key);

  Future<void> write(String key, String value);

  Future<void> delete(String key);
}
