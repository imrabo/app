import 'package:dio/dio.dart';
import '../../domain/entities/auth_failure.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../auth_service.dart' as auth_data;
import '../../../devices/domain/repositories/device_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({
    required auth_data.AuthService service,
    required DeviceRepository deviceRepository,
  }) : _service = service,
       _deviceRepository = deviceRepository;

  final auth_data.AuthService _service;
  final DeviceRepository _deviceRepository;

  Future<T> _guard<T>(Future<T> Function() operation) async {
    try {
      return await operation();
    } on DioException catch (error) {
      final body = error.response?.data;
      if (body is Map && body['detail'] is String) {
        throw AuthFailure(body['detail'] as String);
      }
      if (body is Map && body['message'] is String) {
        throw AuthFailure(body['message'] as String);
      }
      if (error.response == null) {
        throw const AuthFailure('Unable to reach the ImRabo API. Check your connection and API URL configuration.');
      }
      throw AuthFailure(error.message ?? 'The authentication request failed.');
    }
  }

  @override
  Future<void> register({required String name, required String email, required String password, String? phoneNumber}) =>
      _guard(() => _service.register(name: name, email: email, password: password, phoneNumber: phoneNumber));

  @override
  Future<void> verifyEmail({required String email, required String otp}) =>
      _guard(() => _service.verifyEmail(email: email, otp: otp));

  @override
  Future<void> resendVerification(String email) =>
      _guard(() => _service.resendVerification(email));

  @override
  Future<AuthUser> login({required String email, required String password}) =>
      _guard(() async {
        final user = await _service.login(email: email, password: password);
        await _registerDeviceBestEffort();
        return _toDomain(user);
      });

  @override
  Future<AuthUser?> restoreSession() => _guard(() async {
    final user = await _service.restoreSession();
    if (user == null) return null;
    await _registerDeviceBestEffort();
    return _toDomain(user);
  });

  Future<void> _registerDeviceBestEffort() async {
    try {
      await _deviceRepository.registerCurrentDevice();
    } catch (_) {
      // Device registration is best-effort and must not invalidate authentication.
    }
  }

  AuthUser _toDomain(auth_data.AuthUser user) => AuthUser(
    id: user.id,
    name: user.name,
    email: user.email,
    phoneNumber: user.phoneNumber,
  );

  @override
  Future<bool> hasLocalSession() => _guard(_service.hasStoredAccessToken);

  @override
  Future<void> forgotPassword(String email) =>
      _guard(() => _service.forgotPassword(email));

  @override
  Future<void> resetPassword({required String email, required String otp, required String newPassword}) =>
      _guard(() => _service.resetPassword(email: email, otp: otp, newPassword: newPassword));

  @override
  Future<void> logout({bool allDevices = false}) =>
      _guard(() => _service.logout(allDevices: allDevices));
}
