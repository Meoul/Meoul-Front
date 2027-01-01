import 'package:meoul/shared/repository/repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'user_repository_provider.g.dart';

@Riverpod(keepAlive: true)
UserRepository userRepository(Ref ref) =>
    throw StateError('UserRepository 구현체가 등록되지 않았습니다.');
