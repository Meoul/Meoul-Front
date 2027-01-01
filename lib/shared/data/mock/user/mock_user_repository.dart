import 'package:meoul/core/error/error.dart';
import 'package:meoul/core/storage/storage.dart';
import 'package:meoul/shared/data/token_storage.dart';
import 'package:meoul/shared/entity/entity.dart';
import 'package:meoul/shared/repository/repository.dart';

class MockUserRepository implements UserRepository {
  MockUserRepository({
    required SecureStorage secureStorage,
    this.user = const User(id: '1024', role: UserRole.member, nickname: '가은'),
    this.isNewUser = false,
    this.delay = const Duration(milliseconds: 500),
    this.failure,
  }) : _tokenStorage = TokenStorage(secureStorage);

  final TokenStorage _tokenStorage;
  final User user;
  final bool isNewUser;
  final Duration delay;
  final Failure? failure;

  @override
  Future<SignInResult> signIn(SocialCredential credential) async {
    await _respond();
    await _tokenStorage.write(
      const AuthTokens(
        accessToken: 'mock-access-token',
        refreshToken: 'mock-refresh-token',
      ),
    );
    return (user: user, isNewUser: isNewUser);
  }

  @override
  Future<User?> restore() async {
    if (await _tokenStorage.read() == null) return null;
    await _respond();
    return user;
  }

  @override
  Future<void> signOut() => _tokenStorage.clear();

  Future<void> _respond() async {
    await Future<void>.delayed(delay);
    if (failure case final failure?) throw failure;
  }
}
