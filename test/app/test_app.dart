import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meoul/app/app.dart';
import 'package:meoul/shared/entity/entity.dart';
import 'package:meoul/shared/provider/provider.dart';
import 'package:meoul/shared/repository/repository.dart';

const testUser = User(id: '1', role: UserRole.member);

Future<void> pumpMeoulApp(WidgetTester tester, {User? user = testUser}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        userRepositoryProvider.overrideWithValue(_FakeUserRepository(user)),
      ],
      child: const MeoulApp(),
    ),
  );
  await tester.pumpAndSettle();
}

class _FakeUserRepository implements UserRepository {
  _FakeUserRepository(this._saved);

  final User? _saved;

  @override
  Future<User?> restore() async => _saved;

  @override
  Future<SignInResult> signIn(SocialCredential credential) async =>
      (user: testUser, isNewUser: false);

  @override
  Future<void> signOut() async {}
}
