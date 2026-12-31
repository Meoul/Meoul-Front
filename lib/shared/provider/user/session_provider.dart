import 'package:meoul/shared/entity/entity.dart';
import 'package:meoul/shared/provider/user/user_repository_provider.dart';
import 'package:meoul/shared/repository/repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'session_provider.g.dart';

Duration? _noRetry(int retryCount, Object error) => null;

@Riverpod(keepAlive: true, retry: _noRetry)
class Session extends _$Session {
  @override
  Future<User?> build() => ref.watch(userRepositoryProvider).restore();

  Future<SignInResult> signIn(SocialCredential credential) async {
    final result = await ref.read(userRepositoryProvider).signIn(credential);
    state = AsyncData(result.user);
    return result;
  }

  Future<void> signOut() async {
    await ref.read(userRepositoryProvider).signOut();
    state = const AsyncData(null);
  }
}

@Riverpod(keepAlive: true)
bool isAdmin(Ref ref) =>
    ref.watch(sessionProvider).value?.role == UserRole.admin;
