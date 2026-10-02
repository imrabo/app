import 'package:imrabo/core/services/connectivity/connectivity_service.dart';

class ConnectivityCapability {
  final ConnectivityService service;

  const ConnectivityCapability({required this.service});

  Future<bool> isOnline() => service.isOnline;

  Future<String> getNetworkType() async => (await service.networkType).name;

  Future<Map<String, dynamic>> getStatus() async {
    final type = await service.networkType;
    final online = await service.isOnline;

    return {
      'online': online,
      'networkType': type.name,
    };
  }
}
