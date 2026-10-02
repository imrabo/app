import 'package:imrabo/core/services/device/device_service.dart';

class DeviceCapability {
  final DeviceService service;

  const DeviceCapability({required this.service});

  Future<Map<String, dynamic>> getDeviceInfo() async {
    return {
      'platform': await service.platform,
      'osVersion': await service.operatingSystemVersion,
      'deviceModel': await service.deviceModel,
      'manufacturer': await service.manufacturer,
      'appVersion': await service.appVersion,
      'isPhysicalDevice': await service.isPhysicalDevice,
    };
  }

  Future<Map<String, dynamic>> getBatteryStatus() => service.getBatteryStatus();

  Future<Map<String, dynamic>> getStorageStatus() => service.getStorageStatus();

  Future<String> getLocale() => service.getLocale();

  Future<String> getTimezone() => service.getTimezone();
}
