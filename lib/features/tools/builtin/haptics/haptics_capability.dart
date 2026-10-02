import 'package:imrabo/core/services/haptics/haptic_service.dart';

class HapticsCapability {
  final HapticService service;
  const HapticsCapability({required this.service});
  Future<void> light() => service.light();
  Future<void> medium() => service.medium();
  Future<void> heavy() => service.heavy();
  Future<void> selection() => service.selection();
  Future<void> success() => service.success();
  Future<void> warning() => service.warning();
  Future<void> error() => service.error();
}
