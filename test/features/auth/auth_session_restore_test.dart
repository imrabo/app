import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:imrabo/features/auth/domain/entities/auth_user.dart';
import 'package:imrabo/features/auth/domain/usecases/auth_usecases.dart';
import 'package:imrabo/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:imrabo/features/auth/presentation/bloc/auth_event.dart';
import 'package:imrabo/features/auth/presentation/bloc/auth_state.dart';

class MockAuthUseCases extends Mock implements AuthUseCases {}

void main() {
  test('session restore emits authenticated state when a user is restored', () async {
    final useCases = MockAuthUseCases();
    const user = AuthUser(id: 3, name: 'Restored', email: 'restored@example.com');
    when(() => useCases.restoreSession()).thenAnswer((_) async => user);
    final bloc = AuthBloc(useCases: useCases);
    final expectation = expectLater(bloc.stream, emitsInOrder([
      isA<AuthState>().having((s) => s.status, 'status', AuthStatus.loading),
      isA<AuthState>().having((s) => s.isAuthenticated, 'authenticated', isTrue),
    ]));
    bloc.add(const AuthSessionRestoreRequested());
    await expectation;
    await bloc.close();
  });

  test('session restore emits unauthenticated state when no user exists', () async {
    final useCases = MockAuthUseCases();
    when(() => useCases.restoreSession()).thenAnswer((_) async => null);
    final bloc = AuthBloc(useCases: useCases);
    final expectation = expectLater(bloc.stream, emitsInOrder([
      isA<AuthState>().having((s) => s.status, 'status', AuthStatus.loading),
      isA<AuthState>()
          .having((s) => s.status, 'status', AuthStatus.success)
          .having((s) => s.isAuthenticated, 'authenticated', isFalse),
    ]));
    bloc.add(const AuthSessionRestoreRequested());
    await expectation;
    await bloc.close();
  });
}
