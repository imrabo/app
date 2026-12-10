import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/auth_usecases.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({required AuthUseCases useCases}) : _useCases = useCases, super(const AuthState()) {
    on<AuthRegisterRequested>((event, emit) => _run(emit, () => _useCases.register(name: event.name, email: event.email, password: event.password, phoneNumber: event.phoneNumber), successMessage: 'A verification code was sent to your email.'));
    on<AuthLoginRequested>((event, emit) async {
      if (state.status == AuthStatus.loading) return;
      emit(state.copyWith(status: AuthStatus.loading, clearMessage: true));
      try {
        final user = await _useCases.login(email: event.email, password: event.password);
        emit(state.copyWith(status: AuthStatus.success, user: user, isAuthenticated: true, clearMessage: true));
      } catch (error) { emit(state.copyWith(status: AuthStatus.failure, message: _message(error), isAuthenticated: false, clearUser: true)); }
    });
    on<AuthEmailVerificationRequested>((event, emit) => _run(emit, () => _useCases.verifyEmail(email: event.email, otp: event.otp), successMessage: 'Email verified. Sign in to continue.'));
    on<AuthVerificationResendRequested>((event, emit) => _run(emit, () => _useCases.resendVerification(event.email), successMessage: 'A new verification code was requested.'));
    on<AuthPasswordResetCodeRequested>((event, emit) => _run(emit, () => _useCases.forgotPassword(event.email), successMessage: 'If the account exists, a password reset code has been sent.'));
    on<AuthPasswordResetRequested>((event, emit) => _run(emit, () => _useCases.resetPassword(email: event.email, otp: event.otp, newPassword: event.newPassword), successMessage: 'Password updated. Sign in with your new password.'));
    on<AuthSessionRestoreRequested>((event, emit) async {
      if (state.status == AuthStatus.loading) return;
      emit(state.copyWith(status: AuthStatus.loading, clearMessage: true));
      try {
        final user = await _useCases.restoreSession();
        emit(state.copyWith(status: AuthStatus.success, user: user, isAuthenticated: user != null, clearMessage: true, clearUser: user == null));
      } catch (error) { emit(state.copyWith(status: AuthStatus.failure, message: _message(error), isAuthenticated: false)); }
    });
    on<AuthLogoutRequested>((event, emit) async {
      if (state.status == AuthStatus.loading) return;
      emit(state.copyWith(status: AuthStatus.loading, clearMessage: true));
      try { await _useCases.logout(allDevices: event.allDevices); emit(const AuthState(status: AuthStatus.success)); }
      catch (error) { emit(state.copyWith(status: AuthStatus.failure, message: _message(error))); }
    });
    on<AuthNoticeCleared>((event, emit) => emit(state.copyWith(clearMessage: true, status: AuthStatus.initial)));
  }

  final AuthUseCases _useCases;

  Future<void> _run(Emitter<AuthState> emit, Future<void> Function() action, {required String successMessage}) async {
    if (state.status == AuthStatus.loading) return;
    emit(state.copyWith(status: AuthStatus.loading, clearMessage: true));
    try { await action(); emit(state.copyWith(status: AuthStatus.success, message: successMessage, clearMessage: false)); }
    catch (error) { emit(state.copyWith(status: AuthStatus.failure, message: _message(error))); }
  }

  String _message(Object error) {
    final text = error.toString().replaceFirst('Exception: ', '');
    return text;
  }
}
