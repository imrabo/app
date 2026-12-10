import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:imrabo/core/network/api_auth_interceptor.dart';
import 'package:imrabo/core/services/secure_storage/secure_storage_service.dart';
import 'package:imrabo/features/auth/data/auth_service.dart';

class MockSecureStorage extends Mock implements SecureStorageService {}
class MockHttpClientAdapter extends Mock implements HttpClientAdapter {}

void main() {
  late MockSecureStorage storage;
  late MockHttpClientAdapter adapter;
  late Dio dio;
  late AuthService service;

  setUpAll(() {
    registerFallbackValue(RequestOptions(path: '/'));
  });

  setUp(() {
    storage = MockSecureStorage();
    adapter = MockHttpClientAdapter();
    dio = Dio(BaseOptions(baseUrl: 'https://api.example.com/api/v1'));
    dio.httpClientAdapter = adapter;
    service = AuthService(dio: dio, secureStorage: storage);
  });

  test('login normalizes email, persists access token and maps current user', () async {
    when(() => storage.write(key: ApiAuthInterceptor.accessTokenKey, value: 'access-token')).thenAnswer((_) async {});
    when(() => adapter.fetch(any(), any(), any())).thenAnswer((invocation) async {
      final request = invocation.positionalArguments[0] as RequestOptions;
      if (request.path.endsWith('/auth-user/login')) {
        final body = request.data is String ? jsonDecode(request.data as String) : request.data;
        expect(body, {'email': 'person@example.com', 'password': 'password123'});
        return ResponseBody.fromString(jsonEncode({'data': {'access_token': 'access-token'}}), 200, headers: {'content-type': ['application/json']});
      }
      expect(request.path, endsWith('/auth-user/me'));
      return ResponseBody.fromString(jsonEncode({'data': {'id': 12, 'name': 'Person', 'email': 'person@example.com', 'phone_number': '123'}}), 200, headers: {'content-type': ['application/json']});
    });

    final user = await service.login(email: ' Person@Example.com ', password: 'password123');
    expect(user.id, 12);
    expect(user.phoneNumber, '123');
    verify(() => storage.write(key: ApiAuthInterceptor.accessTokenKey, value: 'access-token')).called(1);
  });

  test('login rejects response without access token', () async {
    when(() => adapter.fetch(any(), any(), any())).thenAnswer((_) async =>
      ResponseBody.fromString(jsonEncode({'data': <String, dynamic>{}}), 200, headers: {'content-type': ['application/json']}));
    expect(service.login(email: 'person@example.com', password: 'password123'), throwsA(isA<FormatException>()));
    verifyNever(() => storage.write(key: any(named: 'key'), value: any(named: 'value')));
  });

  test('unconfigured API base URL is rejected before a request', () async {
    final unconfigured = AuthService(
      dio: Dio(BaseOptions(baseUrl: 'https://api.invalid/api/v1')),
      secureStorage: storage,
    );
    expect(unconfigured.login(email: 'person@example.com', password: 'password123'), throwsA(isA<StateError>()));
    verifyNever(() => adapter.fetch(any(), any(), any()));
  });
}
