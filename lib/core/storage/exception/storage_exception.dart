enum StorageOperation { read, write, delete }

final class StorageException implements Exception {
  const StorageException(this.operation);

  final StorageOperation operation;

  @override
  String toString() => 'StorageException(${operation.name})';
}

Future<T> guardStorage<T>(
  StorageOperation operation,
  Future<T> Function() action,
) async {
  try {
    return await action();
  } catch (error, stackTrace) {
    if (error is! Exception &&
        error is! TypeError &&
        error is! ArgumentError &&
        error is! StateError) {
      rethrow;
    }
    // 플랫폼 오류에 저장값이 포함될 수 있어 작업 종류와 호출 위치만 전달한다.
    Error.throwWithStackTrace(StorageException(operation), stackTrace);
  }
}
