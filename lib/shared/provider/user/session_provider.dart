import 'package:meoul/shared/entity/entity.dart';
import 'package:meoul/shared/provider/user/user_repository_provider.dart';
import 'package:meoul/shared/repository/repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'session_provider.g.dart';

Duration? _noRetry(int retryCount, Object error) => null;

@Riverpod(keepAlive: true, retry: _noRetry)
class Session extends _$Session {
  // 로그아웃이 먼저 시작된 작업의 결과에 덮이지 않도록 순서대로 실행한다.
  Future<void> _pending = Future.value();
  Future<SignInResult>? _signingIn;

  @override
  Future<User?> build() {
    final repository = ref.watch(userRepositoryProvider);
    return _enqueue(repository.restore);
  }

  Future<SignInResult> signIn(SocialCredential credential) =>
      _signingIn ??= _enqueue(() async {
        try {
          final result = await ref
              .read(userRepositoryProvider)
              .signIn(credential);
          state = AsyncData(result.user);
          return result;
        } finally {
          _signingIn = null;
        }
      });

  Future<void> signOut() => _enqueue(() async {
    await ref.read(userRepositoryProvider).signOut();
    state = const AsyncData(null);
  });

  Future<T> _enqueue<T>(Future<T> Function() task) {
    final result = _pending.then((_) => task());
    _pending = result.then((_) {}, onError: (_) {});
    return result;
  }
}

@Riverpod(keepAlive: true)
bool isAdmin(Ref ref) {
  final session = ref.watch(sessionProvider);
  return !session.hasError && session.value?.role == UserRole.admin;
}
