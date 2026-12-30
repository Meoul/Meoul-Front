import 'package:meoul/core/storage/exception/storage_exception.dart';
import 'package:meoul/core/storage/interface/local_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

final class SharedPreferencesAdapter implements LocalStorage {
  SharedPreferencesAdapter({SharedPreferencesAsync? preferences})
    : _preferences = preferences;

  SharedPreferencesAsync? _preferences;

  // 플러그인 초기화 실패도 첫 저장소 작업의 예외로 처리한다.
  SharedPreferencesAsync get _store =>
      _preferences ??= SharedPreferencesAsync();

  static String _prefixedKey(String key) => 'meoul.$key';

  @override
  Future<String?> readString(String key) =>
      guardStorage(StorageOperation.read, () async {
        // Android의 getString은 문자열 목록의 인코딩 결과를 그대로 반환할 수 있다.
        final storageKey = _prefixedKey(key);
        final values = await _store.getAll(allowList: {storageKey});
        return values[storageKey] as String?;
      });

  @override
  Future<void> writeString(String key, String value) => guardStorage(
    StorageOperation.write,
    () => _store.setString(_prefixedKey(key), value),
  );

  @override
  Future<bool?> readBool(String key) => guardStorage(
    StorageOperation.read,
    () => _store.getBool(_prefixedKey(key)),
  );

  @override
  Future<void> writeBool(String key, bool value) => guardStorage(
    StorageOperation.write,
    () => _store.setBool(_prefixedKey(key), value),
  );

  @override
  Future<int?> readInt(String key) => guardStorage(
    StorageOperation.read,
    () => _store.getInt(_prefixedKey(key)),
  );

  @override
  Future<void> writeInt(String key, int value) => guardStorage(
    StorageOperation.write,
    () => _store.setInt(_prefixedKey(key), value),
  );

  @override
  Future<double?> readDouble(String key) => guardStorage(
    StorageOperation.read,
    () => _store.getDouble(_prefixedKey(key)),
  );

  @override
  Future<void> writeDouble(String key, double value) => guardStorage(
    StorageOperation.write,
    () => _store.setDouble(_prefixedKey(key), value),
  );

  @override
  Future<List<String>?> readStringList(String key) =>
      guardStorage(StorageOperation.read, () async {
        final values = await _store.getStringList(_prefixedKey(key));
        return values?.toList();
      });

  @override
  Future<void> writeStringList(String key, List<String> value) => guardStorage(
    StorageOperation.write,
    () => _store.setStringList(_prefixedKey(key), value),
  );

  @override
  Future<void> delete(String key) => guardStorage(
    StorageOperation.delete,
    () => _store.remove(_prefixedKey(key)),
  );
}
