import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:imrabo/features/auth/domain/entities/auth_failure.dart';
import 'package:mocktail/mocktail.dart';
import 'package:imrabo/features/auth/data/auth_service.dart' as data;
import 'package:imrabo/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:imrabo/features/devices/domain/repositories/device_repository.dart';

class MockAuthService extends Mock implements data.AuthService {}
class MockDeviceRepository extends Mock implements DeviceRepository {}

void main() {
  late MockAuthService service;
  late MockDeviceRepository deviceRepository;
  late AuthRepositoryImpl repository;

  setUp(() {
    service = MockAuthService();
    deviceRepository = MockDeviceRepository();
    repository = AuthRepositoryImpl(service: service, deviceRepository: deviceRepository);
  });

  test('login maps data user into domain user and registers device', () async {
    when(() => service.login(email: 'a@example.com', password: 'password123')).thenAnswer((_) async => const data.AuthUser(id: 1, name: 'A', email: 'a@example.com'));
    when(() => deviceRepository.registerCurrentDevice()).thenAnswer((_) async {});
    final user = await repository.login(email: 'a@example.com', password: 'password123');
    expect(user.id, 1);
    expect(user.email, 'a@example.com');
    verify(() => deviceRepository.registerCurrentDevice()).called(1);
  });

  test('API detail errors are translated to a safe domain failure', () async {
    final request = RequestOptions(path: '/auth-user/login');
    when(() => service.login(email: 'a@example.com', password: 'bad')).thenThrow(
      DioException(requestOptions: request, response: Response(requestOptions: request, statusCode: 401, data: {'detail': 'Invalid credentials'})),
    );
    expect(() => repository.login(email: 'a@example.com', password: 'bad'), throwsA(isA<AuthFailure>().having((e) => e.message, 'message', 'Invalid credentials')));
  });

  test('device registration failure does not fail successful login', () async {
    when(() => service.login(email: 'a@example.com', password: 'password123')).thenAnswer((_) async => const data.AuthUser(id: 1, name: 'A', email: 'a@example.com'));
    when(() => deviceRepository.registerCurrentDevice()).thenThrow(StateError('offline'));
    expect(await repository.login(email: 'a@example.com', password: 'password123'), isNotNull);
  });

  test('restore session returns null without registering a device', () async {
    when(() => service.restoreSession()).thenAnswer((_) async => null);
    expect(await repository.restoreSession(), isNull);
    verifyNever(() => deviceRepository.registerCurrentDevice());
  });

  test('restore session maps user and attempts device registration', () async {
    when(() => service.restoreSession()).thenAnswer((_) async => const data.AuthUser(id: 2, name: 'B', email: 'b@example.com'));
    when(() => deviceRepository.registerCurrentDevice()).thenAnswer((_) async {});
    expect((await repository.restoreSession())?.id, 2);
    verify(() => deviceRepository.registerCurrentDevice()).called(1);
  });
}
