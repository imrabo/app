import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:imrabo/features/devices/data/device_registration_service.dart';
import 'package:imrabo/features/devices/data/repositories/device_repository_impl.dart';

class MockDeviceRegistrationService extends Mock implements DeviceRegistrationService {}

void main() {
  test('repository implementation delegates device registration', () async {
    final service = MockDeviceRegistrationService();
    when(() => service.registerCurrentDevice()).thenAnswer((_) async {});
    final repository = DeviceRepositoryImpl(service);
    await repository.registerCurrentDevice();
    verify(() => service.registerCurrentDevice()).called(1);
  });

  test('repository implementation preserves registration errors', () async {
    final service = MockDeviceRegistrationService();
    when(() => service.registerCurrentDevice()).thenThrow(StateError('device API unavailable'));
    final repository = DeviceRepositoryImpl(service);
    expect(repository.registerCurrentDevice(), throwsA(isA<StateError>()));
  });
}
