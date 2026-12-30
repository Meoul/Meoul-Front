import 'package:dio/dio.dart';

final class RequestHeadersInterceptor extends Interceptor {
  RequestHeadersInterceptor({required String appVersion})
    : _appVersion = appVersion.trim() {
    if (_appVersion.isEmpty || _appVersion.contains(RegExp(r'[\r\n]'))) {
      throw ArgumentError('앱 버전을 확인해 주세요.');
    }
  }

  final String _appVersion;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers.putIfAbsent(
      Headers.acceptHeader,
      () => Headers.jsonContentType,
    );
    options.headers['X-App-Version'] = _appVersion;
    handler.next(options);
  }
}
