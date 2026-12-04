import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Adds the customer access token to requests and refreshes it once after a 401.
/// Refresh tokens are held by the platform cookie jar; they are never exposed
/// to Dart or stored as application data.
class ApiAuthInterceptor extends Interceptor {
  ApiAuthInterceptor({
    required Dio apiDio,
    required Dio refreshDio,
    required FlutterSecureStorage secureStorage,
  })  : _apiDio = apiDio,
        _refreshDio = refreshDio,
        _secureStorage = secureStorage;

  final Dio _apiDio;
  final Dio _refreshDio;
  final FlutterSecureStorage _secureStorage;
  Future<String?>? _refreshing;

  static const accessTokenKey = 'imrabo.access_token';

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _secureStorage.read(key: accessTokenKey);
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final request = err.requestOptions;
    final isAuthRequest = request.path.contains('/auth-user/login') ||
        request.path.contains('/auth-user/register') ||
        request.path.contains('/auth-user/refresh') ||
        request.path.contains('/auth-user/verify-email');
    if (err.response?.statusCode != 401 ||
        request.extra['authRetried'] == true ||
        isAuthRequest) {
      handler.next(err);
      return;
    }

    try {
      final token = await (_refreshing ??= _refreshAccessToken());
      _refreshing = null;
      if (token == null) {
        await _secureStorage.delete(key: accessTokenKey);
        handler.next(err);
        return;
      }
      request
        ..headers['Authorization'] = 'Bearer $token'
        ..extra['authRetried'] = true;
      handler.resolve(await _apiDio.fetch<dynamic>(request));
    } catch (_) {
      _refreshing = null;
      await _secureStorage.delete(key: accessTokenKey);
      handler.next(err);
    }
  }

  Future<String?> _refreshAccessToken() async {
    try {
      final response = await _refreshDio.post<dynamic>('/auth-user/refresh');
      final body = response.data;
      final payload = body is Map && body['data'] is Map
          ? body['data'] as Map
          : body;
      final token = payload is Map ? payload['access_token'] : null;
      if (token is! String || token.isEmpty) return null;
      await _secureStorage.write(key: accessTokenKey, value: token);
      return token;
    } on DioException {
      return null;
    }
  }
}
