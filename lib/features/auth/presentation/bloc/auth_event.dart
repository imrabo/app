abstract class AuthEvent {
  const AuthEvent();
}
class AuthRegisterRequested extends AuthEvent {
  const AuthRegisterRequested({required this.name, required this.email, required this.password, this.phoneNumber});
  final String name, email, password;
  final String? phoneNumber;
}
class AuthLoginRequested extends AuthEvent {
  const AuthLoginRequested({required this.email, required this.password});
  final String email, password;
}
class AuthEmailVerificationRequested extends AuthEvent {
  const AuthEmailVerificationRequested({required this.email, required this.otp});
  final String email, otp;
}
class AuthVerificationResendRequested extends AuthEvent {
  const AuthVerificationResendRequested(this.email);
  final String email;
}
class AuthPasswordResetCodeRequested extends AuthEvent {
  const AuthPasswordResetCodeRequested(this.email);
  final String email;
}
class AuthPasswordResetRequested extends AuthEvent {
  const AuthPasswordResetRequested({required this.email, required this.otp, required this.newPassword});
  final String email, otp, newPassword;
}
class AuthSessionRestoreRequested extends AuthEvent {
  const AuthSessionRestoreRequested();
}
class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested({this.allDevices = false});
  final bool allDevices;
}
class AuthNoticeCleared extends AuthEvent {
  const AuthNoticeCleared();
}
