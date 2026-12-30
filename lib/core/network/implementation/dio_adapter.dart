import 'package:dio/dio.dart';
import 'package:meoul/core/config/config.dart';
import 'package:meoul/core/network/interceptor/request_headers_interceptor.dart';
import 'package:meoul/core/network/interface/api_client.dart';
import 'package:meoul/core/network/mapper/dio_failure_mapper.dart';

final class DioAdapter implements ApiClient {
  DioAdapter({
    required Env env,
    required String appVersion,
    Iterable<Interceptor> interceptors = const [],
    HttpClientAdapter? httpClientAdapter,
  }) : _dio = Dio(
         BaseOptions(
           baseUrl: env.apiBaseUrl,
           connectTimeout: const Duration(seconds: 10),
           sendTimeout: const Duration(seconds: 10),
           receiveTimeout: const Duration(seconds: 15),
         ),
       ) {
    if (httpClientAdapter != null) {
      _dio.httpClientAdapter = httpClientAdapter;
    }
    _dio.transformer = _ResponseTransformer(_dio.transformer);
    _dio.interceptors
      ..add(RequestHeadersInterceptor(appVersion: appVersion))
      ..addAll(interceptors);
  }

  final Dio _dio;

  @override
  Future<Object?> request(
    HttpMethod method,
    String path, {
    Map<String, Object?>? queryParameters,
    Map<String, Object?>? body,
    Map<String, String>? headers,
  }) async {
    // 절대 URL을 넘기면 Dio가 baseUrl을 무시하고 공통 헤더를 다른 서버로 보낸다.
    final uri = Uri.tryParse(path);
    if (uri == null ||
        uri.hasScheme ||
        uri.hasAuthority ||
        uri.hasFragment ||
        path.trim().isEmpty) {
      throw ArgumentError('API 서버 기준 경로를 입력해 주세요.');
    }

    try {
      final response = await _dio.request<Object?>(
        path.startsWith('/') ? path : '/$path',
        queryParameters: queryParameters,
        data: body,
        options: Options(method: method.name.toUpperCase(), headers: headers),
      );
      return response.data;
    } on DioException catch (error, stackTrace) {
      Error.throwWithStackTrace(DioFailureMapper.map(error), stackTrace);
    }
  }

  @override
  void close() => _dio.close();
}

final class _ResponseTransformer implements Transformer {
  const _ResponseTransformer(this._delegate);

  final Transformer _delegate;

  @override
  Future<String> transformRequest(RequestOptions options) =>
      _delegate.transformRequest(options);

  @override
  Future<Object?> transformResponse(
    RequestOptions options,
    ResponseBody responseBody,
  ) async {
    try {
      return await _delegate.transformResponse(options, responseBody);
    } on Exception catch (error) {
      if (options.validateStatus(responseBody.statusCode)) rethrow;
      if (error is DioException && CancelToken.isCancel(error)) rethrow;

      // Dio가 본문 변환 이후에도 원래 상태 코드로 badResponse를 만들도록 한다.
      return null;
    }
  }
}
