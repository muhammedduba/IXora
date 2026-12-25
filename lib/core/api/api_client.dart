import 'package:dio/dio.dart';

import '../session/session.dart';
import 'api_urls.dart';

/// An error the user can read.
class ApiException implements Exception {
  const ApiException(this.message, {this.offline = false, this.status});
  final String message;
  final bool offline;
  final int? status;

  @override
  String toString() => message;
}

/// Thin wrapper over Dio that talks to [ApiUrls.baseUrl] and turns failures
/// into [ApiException]s with plain messages.
class ApiClient {
  ApiClient({Dio? dio, this.session}) : _dio = dio ?? Dio();

  final Dio _dio;
  Session? session;

  /// Lets tests route requests straight into the mock server.
  HttpClientAdapter? adapterOverride;

  Options _options() => Options(
        headers: {
          if ((session?.token ?? '').isNotEmpty) 'Authorization': 'Bearer ${session!.token}',
        },
      );

  Future<T> _send<T>(Future<Response<dynamic>> Function(Dio dio) call) async {
    _dio.options
      ..baseUrl = ApiUrls.baseUrl
      ..connectTimeout = const Duration(seconds: 15)
      ..receiveTimeout = const Duration(seconds: 40)
      ..contentType = Headers.jsonContentType;
    if (adapterOverride != null) _dio.httpClientAdapter = adapterOverride!;
    try {
      final res = await call(_dio);
      return res.data as T;
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  static ApiException _map(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return const ApiException("Can't reach the Ixora server. Check the address and the network.", offline: true);
      case DioExceptionType.cancel:
        return const ApiException('The request was cancelled.');
      case DioExceptionType.badResponse:
        final data = e.response?.data;
        String? msg;
        if (data is Map && data['message'] != null) msg = '${data['message']}';
        if (data is String && data.trim().isNotEmpty && data.length < 200) msg = data;
        return ApiException(msg ?? 'Something went wrong (${e.response?.statusCode}).', status: e.response?.statusCode);
      default:
        return const ApiException("Can't reach the Ixora server. Check the address and the network.", offline: true);
    }
  }

  Future<T> get<T>(String path, {Map<String, dynamic>? query}) =>
      _send<T>((d) => d.get(path, queryParameters: query, options: _options()));

  Future<T> post<T>(String path, {Object? body, Map<String, dynamic>? query}) =>
      _send<T>((d) => d.post(path, data: body, queryParameters: query, options: _options()));

  Future<T> put<T>(String path, {Object? body, Map<String, dynamic>? query}) =>
      _send<T>((d) => d.put(path, data: body, queryParameters: query, options: _options()));

  Future<T> delete<T>(String path, {Object? body, Map<String, dynamic>? query}) =>
      _send<T>((d) => d.delete(path, data: body, queryParameters: query, options: _options()));
}
