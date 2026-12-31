import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/core/error/error.dart';
import 'package:meoul/core/storage/storage.dart';
import 'package:meoul/shared/data/data.dart';
import 'package:meoul/shared/data/mock/mock.dart';
import 'package:meoul/shared/entity/entity.dart';

void main() {
  const credential = SocialCredential(
    provider: SocialProvider.kakao,
    token: 'social-token',
  );
  late SecureStorage secureStorage;

  setUp(() => secureStorage = _FakeSecureStorage());

  MockUserRepository repository({Failure? failure}) => MockUserRepository(
    secureStorage: secureStorage,
    delay: Duration.zero,
    failure: failure,
  );

  test('로그인한 적이 없으면 복원할 사용자가 없다', () async {
    expect(await repository().restore(), isNull);
  });

  test('로그인하면 저장소를 새로 만들어도 사용자를 복원한다', () async {
    final result = await repository().signIn(credential);

    expect(await repository().restore(), result.user);
  });

  test('로그아웃하면 토큰을 지우고 사용자를 복원하지 않는다', () async {
    await repository().signIn(credential);

    await repository().signOut();

    expect(await secureStorage.read('auth.accessToken'), isNull);
    expect(await secureStorage.read('auth.refreshToken'), isNull);
    expect(await repository().restore(), isNull);
  });

  test('로그인에 실패하면 토큰을 저장하지 않는다', () async {
    await expectLater(
      repository(failure: const NetworkFailure()).signIn(credential),
      throwsA(isA<NetworkFailure>()),
    );

    expect(await TokenStorage(secureStorage).read(), isNull);
  });
}

class _FakeSecureStorage implements SecureStorage {
  final _values = <String, String>{};

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String value) async => _values[key] = value;

  @override
  Future<void> delete(String key) async => _values.remove(key);
}
