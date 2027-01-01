import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/core/storage/storage.dart';
import 'package:meoul/shared/data/data.dart';

void main() {
  const oldTokens = AuthTokens(accessToken: 'a1', refreshToken: 'r1');
  const newTokens = AuthTokens(accessToken: 'a2', refreshToken: 'r2');
  late _FakeSecureStorage secureStorage;
  late TokenStorage tokenStorage;

  setUp(() {
    secureStorage = _FakeSecureStorage();
    tokenStorage = TokenStorage(secureStorage);
  });

  Future<void> expectTokens(AuthTokens expected) async {
    final tokens = await tokenStorage.read();
    expect(tokens?.accessToken, expected.accessToken);
    expect(tokens?.refreshToken, expected.refreshToken);
  }

  test('저장한 두 토큰을 읽고 함께 지운다', () async {
    await tokenStorage.write(oldTokens);
    await expectTokens(oldTokens);

    await tokenStorage.clear();
    expect(await tokenStorage.read(), isNull);
  });

  test('저장이나 삭제에 실패하면 기존 두 토큰을 그대로 유지한다', () async {
    await tokenStorage.write(oldTokens);
    secureStorage.fails = true;

    await expectLater(tokenStorage.write(newTokens), throwsException);
    await expectTokens(oldTokens);

    await expectLater(tokenStorage.clear(), throwsException);
    await expectTokens(oldTokens);
  });
}

class _FakeSecureStorage implements SecureStorage {
  final _values = <String, String>{};
  bool fails = false;

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String value) async {
    if (fails) throw Exception('저장 실패');
    _values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    if (fails) throw Exception('삭제 실패');
    _values.remove(key);
  }
}
