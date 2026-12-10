import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:imrabo/features/auth/domain/entities/auth_user.dart';
import 'package:imrabo/features/auth/domain/usecases/auth_usecases.dart';
import 'package:imrabo/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:imrabo/features/auth/presentation/bloc/auth_event.dart';
import 'package:imrabo/features/auth/presentation/bloc/auth_state.dart';

class MockAuthUseCases extends Mock implements AuthUseCases {}

void main() {
  late MockAuthUseCases useCases;
  late AuthBloc bloc;

  setUp(() {
    useCases = MockAuthUseCases();
    bloc = AuthBloc(useCases: useCases);
  });

  tearDown(() => bloc.close());

  test('login emits loading then authenticated state', () async {
    const user = AuthUser(id: 1, name: 'A', email: 'a@example.com');
    when(() => useCases.login(email: 'a@example.com', password: 'password123')).thenAnswer((_) async => user);
    final expectation = expectLater(
      bloc.stream,
      emitsInOrder([
        isA<AuthState>().having((s) => s.status, 'status', AuthStatus.loading),
        isA<AuthState>()
            .having((s) => s.status, 'status', AuthStatus.success)
            .having((s) => s.isAuthenticated, 'authenticated', isTrue)
            .having((s) => s.user, 'user', user),
      ]),
    );
    bloc.add(const AuthLoginRequested(email: 'a@example.com', password: 'password123'));
    await expectation;
    verify(() => useCases.login(email: 'a@example.com', password: 'password123')).called(1);
  });

  test('login failure emits failure state and does not authenticate', () async {
    when(() => useCases.login(email: 'a@example.com', password: 'bad')).thenThrow(StateError('unauthorized'));
    final expectation = expectLater(
      bloc.stream,
      emitsInOrder([
        isA<AuthState>().having((s) => s.status, 'status', AuthStatus.loading),
        isA<AuthState>()
            .having((s) => s.status, 'status', AuthStatus.failure)
            .having((s) => s.isAuthenticated, 'authenticated', isFalse)
            .having((s) => s.message, 'message', contains('unauthorized')),
      ]),
    );
    bloc.add(const AuthLoginRequested(email: 'a@example.com', password: 'bad'));
    await expectation;
  });

  test('registration emits success notice without authenticating', () async {
    when(() => useCases.register(name: 'A', email: 'a@example.com', password: 'password123', phoneNumber: null)).thenAnswer((_) async {});
    final expectation = expectLater(
      bloc.stream,
      emitsInOrder([
        isA<AuthState>().having((s) => s.status, 'status', AuthStatus.loading),
        isA<AuthState>()
            .having((s) => s.status, 'status', AuthStatus.success)
            .having((s) => s.isAuthenticated, 'authenticated', isFalse)
            .having((s) => s.message, 'message', contains('verification code')),
      ]),
    );
    bloc.add(const AuthRegisterRequested(name: 'A', email: 'a@example.com', password: 'password123'));
    await expectation;
  });

  test('verification failure is represented in state', () async {
    when(() => useCases.verifyEmail(email: 'a@example.com', otp: '000000')).thenThrow(FormatException('invalid code'));
    final expectation = expectLater(
      bloc.stream,
      emitsInOrder([
        isA<AuthState>().having((s) => s.status, 'status', AuthStatus.loading),
        isA<AuthState>()
            .having((s) => s.status, 'status', AuthStatus.failure)
            .having((s) => s.message, 'message', contains('invalid code')),
      ]),
    );
    bloc.add(const AuthEmailVerificationRequested(email: 'a@example.com', otp: '000000'));
    await expectation;
  });

  test('password recovery and resend events call corresponding use cases', () async {
    when(() => useCases.forgotPassword('a@example.com')).thenAnswer((_) async {});
    when(() => useCases.resendVerification('a@example.com')).thenAnswer((_) async {});
    bloc.add(const AuthPasswordResetCodeRequested('a@example.com'));
    await Future<void>.delayed(Duration.zero);
    bloc.add(const AuthVerificationResendRequested('a@example.com'));
    await Future<void>.delayed(Duration.zero);
    verify(() => useCases.forgotPassword('a@example.com')).called(1);
    verify(() => useCases.resendVerification('a@example.com')).called(1);
  });

  test('reset password and logout events delegate arguments', () async {
    when(() => useCases.resetPassword(email: 'a@example.com', otp: '123456', newPassword: 'newpassword123')).thenAnswer((_) async {});
    when(() => useCases.logout(allDevices: true)).thenAnswer((_) async {});
    bloc.add(const AuthPasswordResetRequested(email: 'a@example.com', otp: '123456', newPassword: 'newpassword123'));
    await Future<void>.delayed(Duration.zero);
    bloc.add(const AuthLogoutRequested(allDevices: true));
    await Future<void>.delayed(Duration.zero);
    verify(() => useCases.resetPassword(email: 'a@example.com', otp: '123456', newPassword: 'newpassword123')).called(1);
    verify(() => useCases.logout(allDevices: true)).called(1);
  });
}
