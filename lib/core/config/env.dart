final class Env {
  factory Env({
    String useMock = const String.fromEnvironment('USE_MOCK'),
    String apiBaseUrl = const String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'https://api.meoul.app',
    ),
  }) {
    final mock = bool.tryParse(useMock);
    if (mock == null) {
      throw const FormatException('USE_MOCK은 true 또는 false로 설정해야 합니다.');
    }

    final url = apiBaseUrl.trim();
    final uri = Uri.tryParse(url);
    if (uri == null ||
        (uri.scheme != 'https' && uri.scheme != 'http') ||
        uri.host.isEmpty ||
        uri.port < 1 ||
        uri.port > 65535 ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment ||
        url.contains(RegExp(r'[\s<>\\]'))) {
      throw const FormatException('API_BASE_URL에 올바른 서버 주소를 입력해 주세요.');
    }

    return Env._(mock, url.replaceFirst(RegExp(r'/+$'), ''));
  }

  const Env._(this.useMock, this.apiBaseUrl);

  final bool useMock;
  final String apiBaseUrl;
}
