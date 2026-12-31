enum SocialProvider { kakao, google, apple }

class SocialCredential {
  const SocialCredential({
    required this.provider,
    required this.token,
    this.idToken,
    this.consentVersion,
  });

  final SocialProvider provider;
  final String token;
  final String? idToken;
  final int? consentVersion;
}
