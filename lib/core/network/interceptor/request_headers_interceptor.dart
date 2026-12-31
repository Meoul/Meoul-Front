import 'package:dio/dio.dart';
import 'package:meoul/core/config/config.dart';

final class RequestHeadersInterceptor extends Interceptor {
  RequestHeadersInterceptor({required String appVersion})
    : _appVersion =
          tryParseAppVersion(appVersion) ??
          (throw ArgumentError('앱 버전을 확인해 주세요.', 'appVersion'));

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
