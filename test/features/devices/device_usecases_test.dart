import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:imrabo/features/devices/domain/repositories/device_repository.dart';
import 'package:imrabo/features/devices/domain/usecases/device_usecases_impl.dart';

class MockDeviceRepository extends Mock implements DeviceRepository {}

void main() {
  test('register current device delegates to repository', () async {
    final repository = MockDeviceRepository();
    when(() => repository.registerCurrentDevice()).thenAnswer((_) async {});
    final useCases = DeviceUseCasesImpl(repository);
    await useCases.registerCurrentDevice();
    verify(() => repository.registerCurrentDevice()).called(1);
  });

  test('device registration failure is propagated to its caller', () async {
    final repository = MockDeviceRepository();
    when(() => repository.registerCurrentDevice()).thenThrow(StateError('offline'));
    final useCases = DeviceUseCasesImpl(repository);
    expect(useCases.registerCurrentDevice(), throwsA(isA<StateError>()));
  });
}
