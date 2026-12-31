import 'package:freezed_annotation/freezed_annotation.dart';

part 'user.freezed.dart';

enum UserRole { member, admin }

@freezed
abstract class User with _$User {
  const factory User({
    required String id,
    required UserRole role,
    String? nickname,
  }) = _User;
}
