enum HttpMethod { get, post, put, patch, delete }

abstract interface class ApiClient {
  /// 서버 기준 경로로 요청한다. 본문이 없거나 JSON null이면 null을 반환한다.
  Future<Object?> request(
    HttpMethod method,
    String path, {
    Map<String, Object?>? queryParameters,
    Map<String, Object?>? body,
    Map<String, String>? headers,
  });

  void close();
}
