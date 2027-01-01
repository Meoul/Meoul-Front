import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/core/error/error.dart';
import 'package:meoul/shared/entity/entity.dart';
import 'package:meoul/shared/provider/provider.dart';
import 'package:meoul/shared/repository/repository.dart';

void main() {
  const member = User(id: '1', role: UserRole.member);
  const admin = User(id: '2', role: UserRole.admin);
  const credential = SocialCredential(
    provider: SocialProvider.kakao,
    token: 'social-token',
  );

  ProviderContainer createContainer(UserRepository repository) =>
      ProviderContainer.test(
        overrides: [userRepositoryProvider.overrideWithValue(repository)],
      );

  test('저장된 세션이 있으면 사용자를 복원한다', () async {
    final container = createContainer(_FakeUserRepository(saved: member));

    expect(await container.read(sessionProvider.future), member);
  });

  test('로그인하면 사용자가 생기고 로그아웃하면 사라진다', () async {
    final container = createContainer(_FakeUserRepository());
    expect(await container.read(sessionProvider.future), isNull);

    await container.read(sessionProvider.notifier).signIn(credential);
    expect(container.read(sessionProvider).value, member);

    await container.read(sessionProvider.notifier).signOut();
    expect(container.read(sessionProvider).value, isNull);
  });

  test('로그인에 실패하면 로그아웃 상태를 유지하고 다시 로그인할 수 있다', () async {
    final repository = _FakeUserRepository();
    final container = createContainer(repository);
    await container.read(sessionProvider.future);
    final session = container.read(sessionProvider.notifier);
    repository.failure = const NetworkFailure();

    await expectLater(
      session.signIn(credential),
      throwsA(isA<NetworkFailure>()),
    );
    expect(container.read(sessionProvider).value, isNull);

    repository.failure = null;
    await session.signIn(credential);
    expect(container.read(sessionProvider).value, member);
  });

  test('로그인 중에 다시 로그인해도 요청은 한 번만 보낸다', () async {
    final repository = _FakeUserRepository();
    final container = createContainer(repository);
    await container.read(sessionProvider.future);
    final session = container.read(sessionProvider.notifier);

    await Future.wait([session.signIn(credential), session.signIn(credential)]);

    expect(repository.signInCount, 1);
  });

  test('로그인 중에 로그아웃하면 로그아웃 상태로 끝난다', () async {
    final repository = _FakeUserRepository();
    final container = createContainer(repository);
    await container.read(sessionProvider.future);
    final session = container.read(sessionProvider.notifier);

    await Future.wait([session.signIn(credential), session.signOut()]);

    expect(container.read(sessionProvider).value, isNull);
    expect(repository.saved, isNull);
  });

  test('세션 복원 중에 로그아웃하면 로그아웃 상태로 끝난다', () async {
    final repository = _FakeUserRepository(saved: member);
    final container = createContainer(repository);
    container.listen(sessionProvider, (_, _) {});

    await container.read(sessionProvider.notifier).signOut();
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(container.read(sessionProvider).value, isNull);
    expect(repository.saved, isNull);
  });

  test('운영자로 로그인했을 때만 운영자로 판단한다', () async {
    for (final (user, expected) in [
      (null, false),
      (member, false),
      (admin, true),
    ]) {
      final container = createContainer(_FakeUserRepository(saved: user));
      await container.read(sessionProvider.future);

      expect(container.read(isAdminProvider), expected);
    }
  });

  test('세션을 다시 복원하다 실패하면 운영자로 판단하지 않는다', () async {
    final repository = _FakeUserRepository(saved: admin);
    final container = createContainer(repository);
    await container.read(sessionProvider.future);

    repository.failure = const NetworkFailure();
    container.invalidate(sessionProvider);
    await expectLater(
      container.read(sessionProvider.future),
      throwsA(isA<NetworkFailure>()),
    );

    expect(container.read(isAdminProvider), isFalse);
  });
}

class _FakeUserRepository implements UserRepository {
  _FakeUserRepository({this.saved});

  User? saved;
  Failure? failure;
  int signInCount = 0;

  @override
  Future<User?> restore() async {
    final user = saved;
    await _respond();
    return user;
  }

  @override
  Future<SignInResult> signIn(SocialCredential credential) async {
    signInCount++;
    await _respond();
    const user = User(id: '1', role: UserRole.member);
    saved = user;
    return (user: user, isNewUser: false);
  }

  @override
  Future<void> signOut() async => saved = null;

  Future<void> _respond() async {
    await Future<void>.delayed(const Duration(milliseconds: 10));
    if (failure case final failure?) throw failure;
  }
}
