/// 일반 설정값을 저장한다. 키가 없으면 null을 반환하고, 타입이 다르거나
/// 저장소에 접근할 수 없으면 StorageException을 던진다.
abstract interface class LocalStorage {
  Future<String?> readString(String key);
  Future<void> writeString(String key, String value);

  Future<bool?> readBool(String key);
  Future<void> writeBool(String key, bool value);

  Future<int?> readInt(String key);
  Future<void> writeInt(String key, int value);

  Future<double?> readDouble(String key);
  Future<void> writeDouble(String key, double value);

  Future<List<String>?> readStringList(String key);
  Future<void> writeStringList(String key, List<String> value);

  Future<void> delete(String key);
}
