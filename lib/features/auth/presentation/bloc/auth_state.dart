import '../../domain/entities/auth_user.dart';

enum AuthStatus { initial, loading, success, failure }

class AuthState {
  const AuthState({this.status = AuthStatus.initial, this.user, this.message, this.isAuthenticated = false});
  final AuthStatus status;
  final AuthUser? user;
  final String? message;
  final bool isAuthenticated;

  AuthState copyWith({AuthStatus? status, AuthUser? user, String? message, bool clearMessage = false, bool? isAuthenticated}) =>
      AuthState(status: status ?? this.status, user: user ?? this.user, message: clearMessage ? null : message ?? this.message, isAuthenticated: isAuthenticated ?? this.isAuthenticated);
}
