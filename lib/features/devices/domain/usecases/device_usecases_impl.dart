import '../repositories/device_repository.dart';
import 'device_usecases.dart';

class DeviceUseCasesImpl implements DeviceUseCases {
  const DeviceUseCasesImpl(this.repository);

  final DeviceRepository repository;

  @override
  Future<void> registerCurrentDevice() => repository.registerCurrentDevice();
}
