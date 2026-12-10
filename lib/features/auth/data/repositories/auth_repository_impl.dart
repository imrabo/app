import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../auth_service.dart';
import '../../../devices/domain/repositories/device_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({
    required AuthService service,
    required DeviceRepository deviceRepository,
  }) : _service = service,
       _deviceRepository = deviceRepository;

  final AuthService _service;
  final DeviceRepository _deviceRepository;

  @override
  Future<void> register({required String name, required String email, required String password, String? phoneNumber}) =>
      _service.register(name: name, email: email, password: password, phoneNumber: phoneNumber);

  @override
  Future<void> verifyEmail({required String email, required String otp}) =>
      _service.verifyEmail(email: email, otp: otp);

  @override
  Future<void> resendVerification(String email) => _service.resendVerification(email);

  @override
  Future<AuthUser> login({required String email, required String password}) async {
    final user = await _service.login(email: email, password: password);
    try {
      await _deviceRepository.registerCurrentDevice();
    } catch (_) {
      // Device registration is best-effort and must never invalidate a successful sign-in.
    }
    return AuthUser(id: user.id, name: user.name, email: user.email, phoneNumber: user.phoneNumber);
  }

  @override
  Future<AuthUser?> restoreSession() async {
    final user = await _service.restoreSession();
    if (user == null) return null;
    return AuthUser(id: user.id, name: user.name, email: user.email, phoneNumber: user.phoneNumber);
  }

  @override
  Future<void> forgotPassword(String email) => _service.forgotPassword(email);

  @override
  Future<void> resetPassword({required String email, required String otp, required String newPassword}) =>
      _service.resetPassword(email: email, otp: otp, newPassword: newPassword);

  @override
  Future<void> logout({bool allDevices = false}) => _service.logout(allDevices: allDevices);
}
