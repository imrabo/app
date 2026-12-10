import 'package:imrabo/core/services/connectivity/connectivity_service.dart';
import 'package:imrabo/core/services/device/device_service.dart';

class SystemCapability {
  final DeviceService deviceService;
  final ConnectivityService connectivityService;
  const SystemCapability({
    required this.deviceService,
    required this.connectivityService,
  });

  Future<Map<String, dynamic>> status() async {
    return {
      'platform': await deviceService.platform,
      'osVersion': await deviceService.operatingSystemVersion,
      'locale': await deviceService.getLocale(),
      'timezone': await deviceService.getTimezone(),
      'online': await connectivityService.isOnline,
      'networkType': (await connectivityService.networkType).name,
    };
  }
}
