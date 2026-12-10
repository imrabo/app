import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:imrabo/features/auth/domain/entities/auth_user.dart';
import 'package:imrabo/features/auth/domain/repositories/auth_repository.dart';
import 'package:imrabo/features/auth/domain/usecases/auth_usecases_impl.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  late AuthUseCasesImpl useCases;
  const user = AuthUser(id: 7, name: 'Test User', email: 'test@example.com');

  setUp(() {
    repository = MockAuthRepository();
    useCases = AuthUseCasesImpl(repository);
  });

  test('register delegates normalized input unchanged to repository contract', () async {
    when(() => repository.register(name: 'Test', email: 'test@example.com', password: 'password123', phoneNumber: '123')).thenAnswer((_) async {});
    await useCases.register(name: 'Test', email: 'test@example.com', password: 'password123', phoneNumber: '123');
    verify(() => repository.register(name: 'Test', email: 'test@example.com', password: 'password123', phoneNumber: '123')).called(1);
  });

  test('login returns domain user', () async {
    when(() => repository.login(email: 'test@example.com', password: 'password123')).thenAnswer((_) async => user);
    expect(await useCases.login(email: 'test@example.com', password: 'password123'), user);
  });

  test('login propagates repository failure', () async {
    when(() => repository.login(email: 'test@example.com', password: 'bad')).thenThrow(StateError('unauthorized'));
    expect(() => useCases.login(email: 'test@example.com', password: 'bad'), throwsA(isA<StateError>()));
  });

  test('verification and resend delegate to repository', () async {
    when(() => repository.verifyEmail(email: 'test@example.com', otp: '123456')).thenAnswer((_) async {});
    when(() => repository.resendVerification('test@example.com')).thenAnswer((_) async {});
    await useCases.verifyEmail(email: 'test@example.com', otp: '123456');
    await useCases.resendVerification('test@example.com');
    verify(() => repository.verifyEmail(email: 'test@example.com', otp: '123456')).called(1);
    verify(() => repository.resendVerification('test@example.com')).called(1);
  });

  test('password recovery delegates both operations', () async {
    when(() => repository.forgotPassword('test@example.com')).thenAnswer((_) async {});
    when(() => repository.resetPassword(email: 'test@example.com', otp: '123456', newPassword: 'newpassword123')).thenAnswer((_) async {});
    await useCases.forgotPassword('test@example.com');
    await useCases.resetPassword(email: 'test@example.com', otp: '123456', newPassword: 'newpassword123');
    verify(() => repository.forgotPassword('test@example.com')).called(1);
    verify(() => repository.resetPassword(email: 'test@example.com', otp: '123456', newPassword: 'newpassword123')).called(1);
  });

  test('session restore and local-session fallback delegate', () async {
    when(() => repository.restoreSession()).thenAnswer((_) async => user);
    when(() => repository.hasLocalSession()).thenAnswer((_) async => true);
    expect(await useCases.restoreSession(), user);
    expect(await useCases.hasLocalSession(), isTrue);
  });

  test('logout forwards all-device flag', () async {
    when(() => repository.logout(allDevices: true)).thenAnswer((_) async {});
    await useCases.logout(allDevices: true);
    verify(() => repository.logout(allDevices: true)).called(1);
  });
}
