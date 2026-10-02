import 'package:imrabo/core/services/device/device_service.dart';
import 'package:imrabo/core/services/lifecycle/app_lifecycle_service.dart';

class CoreCapability {
  final DeviceService deviceService;
  final AppLifecycleService lifecycleService;

  const CoreCapability({
    required this.deviceService,
    required this.lifecycleService,
  });

  Future<Map<String, dynamic>> getCurrentTime() async {
    final now = DateTime.now();
    return {
      'iso': now.toUtc().toIso8601String(),
      'local': now.toLocal().toIso8601String(),
      'timezone': await deviceService.getTimezone(),
    };
  }

  Future<Map<String, dynamic>> getAppInfo() async {
    return {
      'platform': await deviceService.platform,
      'osVersion': await deviceService.operatingSystemVersion,
      'appVersion': await deviceService.appVersion,
      'isPhysicalDevice': await deviceService.isPhysicalDevice,
      'lifecycleState': lifecycleService.currentState.name,
    };
  }
}
