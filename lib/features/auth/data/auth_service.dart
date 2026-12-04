import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/network/api_auth_interceptor.dart';

class AuthUser {
  const AuthUser({
    required this.id,
    required this.name,
    required this.email,
    this.phoneNumber,
  });

  final int id;
  final String name;
  final String email;
  final String? phoneNumber;

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
        id: (json['id'] as num).toInt(),
        name: json['name'] as String? ?? '',
        email: json['email'] as String? ?? '',
        phoneNumber: json['phone_number'] as String?,
      );
}

class AuthService {
  AuthService({
    required Dio dio,
    required FlutterSecureStorage secureStorage,
  })  : _dio = dio,
        _secureStorage = secureStorage;

  final Dio _dio;
  final FlutterSecureStorage _secureStorage;

  Map<String, dynamic> _payload(dynamic value) {
    if (value is Map && value['data'] is Map) {
      return Map<String, dynamic>.from(value['data'] as Map);
    }
    if (value is Map) return Map<String, dynamic>.from(value);
    throw const FormatException('Unexpected authentication response.');
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    String? phoneNumber,
  }) async {
    await _dio.post('/auth-user/register', data: {
      'name': name.trim(),
      'email': email.trim().toLowerCase(),
      'password': password,
      if (phoneNumber?.trim().isNotEmpty == true)
        'phone_number': phoneNumber!.trim(),
    });
  }

  Future<void> verifyEmail({
    required String email,
    required String otp,
  }) async {
    await _dio.post('/auth-user/verify-email', data: {
      'email': email.trim().toLowerCase(),
      'otp': otp.trim(),
    });
  }

  Future<void> resendVerification(String email) async {
    await _dio.post('/auth-user/resend-verification', data: {
      'email': email.trim().toLowerCase(),
    });
  }

  Future<AuthUser> login({
    required String email,
    required String password,
  }) async {
    final response = await _dio.post('/auth-user/login', data: {
      'email': email.trim().toLowerCase(),
      'password': password,
    });
    final token = _payload(response.data)['access_token'];
    if (token is! String || token.isEmpty) {
      throw const FormatException('The API did not return an access token.');
    }
    await _secureStorage.write(
      key: ApiAuthInterceptor.accessTokenKey,
      value: token,
    );
    return currentUser();
  }

  Future<AuthUser> currentUser() async {
    final response = await _dio.get('/auth-user/me');
    return AuthUser.fromJson(_payload(response.data));
  }

  Future<AuthUser?> restoreSession() async {
    final token = await _secureStorage.read(
      key: ApiAuthInterceptor.accessTokenKey,
    );
    try {
      if (token == null || token.isEmpty) {
        final refreshed = await _dio.post('/auth-user/refresh');
        final accessToken = _payload(refreshed.data)['access_token'];
        if (accessToken is! String || accessToken.isEmpty) return null;
        await _secureStorage.write(
          key: ApiAuthInterceptor.accessTokenKey,
          value: accessToken,
        );
      }
      return await currentUser();
    } on DioException catch (error) {
      if (error.response?.statusCode == 401) {
        await _secureStorage.delete(
          key: ApiAuthInterceptor.accessTokenKey,
        );
        return null;
      }
      rethrow;
    }
  }

  Future<void> forgotPassword(String email) async {
    await _dio.post('/auth-user/forgot-password', data: {
      'email': email.trim().toLowerCase(),
    });
  }

  Future<void> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    await _dio.post('/auth-user/reset-password', data: {
      'email': email.trim().toLowerCase(),
      'otp': otp.trim(),
      'new_password': newPassword,
    });
  }

  Future<void> logout({bool allDevices = false}) async {
    try {
      await _dio.post(
        allDevices ? '/auth-user/logout-all' : '/auth-user/logout',
      );
    } finally {
      await _secureStorage.delete(
        key: ApiAuthInterceptor.accessTokenKey,
      );
    }
  }
}
