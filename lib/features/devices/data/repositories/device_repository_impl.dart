import '../../domain/repositories/device_repository.dart';
import '../device_registration_service.dart';

class DeviceRepositoryImpl implements DeviceRepository {
  const DeviceRepositoryImpl(this.service);

  final DeviceRegistrationService service;

  @override
  Future<void> registerCurrentDevice() => service.registerCurrentDevice();
}
