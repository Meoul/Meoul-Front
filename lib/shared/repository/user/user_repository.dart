import 'package:meoul/shared/entity/entity.dart';

typedef SignInResult = ({User user, bool isNewUser});

abstract interface class UserRepository {
  Future<SignInResult> signIn(SocialCredential credential);

  Future<User?> restore();

  Future<void> signOut();
}
