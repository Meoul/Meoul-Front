import 'dart:convert';

import 'package:meoul/core/storage/storage.dart';

class AuthTokens {
  const AuthTokens({required this.accessToken, required this.refreshToken});

  final String accessToken;
  final String refreshToken;
}

class TokenStorage {
  const TokenStorage(this._storage);

  static const _tokensKey = 'auth.tokens';

  final SecureStorage _storage;

  Future<AuthTokens?> read() async {
    final saved = await _storage.read(_tokensKey);
    if (saved == null) return null;

    final json = jsonDecode(saved) as Map<String, dynamic>;
    return AuthTokens(
      accessToken: json['accessToken'] as String,
      refreshToken: json['refreshToken'] as String,
    );
  }

  Future<void> write(AuthTokens tokens) => _storage.write(
    _tokensKey,
    jsonEncode({
      'accessToken': tokens.accessToken,
      'refreshToken': tokens.refreshToken,
    }),
  );

  Future<void> clear() => _storage.delete(_tokensKey);
}
