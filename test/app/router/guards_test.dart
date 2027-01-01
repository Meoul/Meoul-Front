import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/app/router/guards.dart';
import 'package:meoul/core/error/error.dart';
import 'package:meoul/shared/entity/entity.dart';

void main() {
  const loading = AsyncLoading<User?>();
  const guest = AsyncData<User?>(null);
  const member = AsyncData<User?>(User(id: '1', role: UserRole.member));
  const admin = AsyncData<User?>(User(id: '2', role: UserRole.admin));
  const failed = AsyncError<User?>(NetworkFailure(), StackTrace.empty);

  for (final (name, session, path, expected) in [
    ('복원 중이면 스플래시로 보낸다', loading, '/home', '/splash'),
    ('복원 중에는 스플래시에 머문다', loading, '/splash', null),
    ('로그인하지 않으면 로그인으로 보낸다', guest, '/home', '/login'),
    ('로그인하지 않아도 로그인 화면은 볼 수 있다', guest, '/login', null),
    ('로그인하지 않아도 없는 주소 안내는 볼 수 있다', guest, '/not-found', null),
    ('복원에 실패하면 로그인으로 보낸다', failed, '/splash', '/login'),
    ('로그인했으면 스플래시에서 홈으로 보낸다', member, '/splash', '/home'),
    ('로그인했으면 로그인 화면에서 홈으로 보낸다', member, '/login', '/home'),
    ('로그인했으면 탭 화면을 볼 수 있다', member, '/pocket', null),
    ('일반 회원은 운영 화면에서 홈으로 보낸다', member, '/admin/reports', '/home'),
    ('운영자는 운영 화면을 볼 수 있다', admin, '/admin/reports', null),
  ]) {
    test(name, () {
      expect(
        redirectByAuth(
          session: session,
          isAdmin: session.value?.role == UserRole.admin,
          path: path,
        ),
        expected,
      );
    });
  }

  test('다시 복원하다 실패하면 이전 사용자가 남아 있어도 로그인으로 보낸다', () async {
    var fails = false;
    final provider = FutureProvider<User?>((ref) async {
      if (fails) throw const NetworkFailure();
      return member.value;
    }, retry: (_, _) => null);
    final container = ProviderContainer.test();
    await container.read(provider.future);

    fails = true;
    container.invalidate(provider);
    await expectLater(
      container.read(provider.future),
      throwsA(isA<NetworkFailure>()),
    );
    final session = container.read(provider);

    expect(session.value, member.value);
    expect(
      redirectByAuth(session: session, isAdmin: false, path: '/home'),
      '/login',
    );
  });
}
