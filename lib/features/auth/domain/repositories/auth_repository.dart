import '../entities/auth_user.dart';

abstract interface class AuthRepository {
  Future<void> register({
    required String name,
    required String email,
    required String password,
    String? phoneNumber,
  });
  Future<void> verifyEmail({required String email, required String otp});
  Future<void> resendVerification(String email);
  Future<AuthUser> login({required String email, required String password});
  Future<AuthUser?> restoreSession();
  Future<bool> hasLocalSession();
  Future<void> forgotPassword(String email);
  Future<void> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  });
  Future<void> logout({bool allDevices = false});
}
