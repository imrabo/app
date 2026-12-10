import '../entities/auth_user.dart';
import '../repositories/auth_repository.dart';
import 'auth_usecases.dart';

class AuthUseCasesImpl implements AuthUseCases {
  const AuthUseCasesImpl(this.repository);

  final AuthRepository repository;

  @override
  Future<void> register({required String name, required String email, required String password, String? phoneNumber}) =>
      repository.register(name: name, email: email, password: password, phoneNumber: phoneNumber);
  @override
  Future<void> verifyEmail({required String email, required String otp}) =>
      repository.verifyEmail(email: email, otp: otp);
  @override
  Future<void> resendVerification(String email) => repository.resendVerification(email);
  @override
  Future<AuthUser> login({required String email, required String password}) =>
      repository.login(email: email, password: password);
  @override
  Future<AuthUser?> restoreSession() => repository.restoreSession();
  @override
  Future<bool> hasLocalSession() => repository.hasLocalSession();
  @override
  Future<void> forgotPassword(String email) => repository.forgotPassword(email);
  @override
  Future<void> resetPassword({required String email, required String otp, required String newPassword}) =>
      repository.resetPassword(email: email, otp: otp, newPassword: newPassword);
  @override
  Future<void> logout({bool allDevices = false}) => repository.logout(allDevices: allDevices);
}
