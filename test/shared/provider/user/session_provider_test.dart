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
    final container = createContainer(_FakeUserRepository(signedIn: member));
    expect(await container.read(sessionProvider.future), isNull);

    await container.read(sessionProvider.notifier).signIn(credential);
    expect(container.read(sessionProvider).value, member);

    await container.read(sessionProvider.notifier).signOut();
    expect(container.read(sessionProvider).value, isNull);
  });

  test('로그인에 실패하면 로그아웃 상태를 유지한다', () async {
    final container = createContainer(
      _FakeUserRepository(failure: const NetworkFailure()),
    );
    await container.read(sessionProvider.future);

    await expectLater(
      container.read(sessionProvider.notifier).signIn(credential),
      throwsA(isA<NetworkFailure>()),
    );
    expect(container.read(sessionProvider).value, isNull);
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
}

class _FakeUserRepository implements UserRepository {
  _FakeUserRepository({this.saved, this.signedIn, this.failure});

  final User? saved;
  final User? signedIn;
  final Failure? failure;

  @override
  Future<User?> restore() async => saved;

  @override
  Future<SignInResult> signIn(SocialCredential credential) async {
    if (failure case final failure?) throw failure;
    return (user: signedIn!, isNewUser: false);
  }

  @override
  Future<void> signOut() async {}
}
