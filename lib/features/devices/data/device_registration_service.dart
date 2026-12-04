import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:imrabo/core/network/backend_api.dart';
import 'package:imrabo/core/services/secure_storage/secure_storage_service.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:uuid/uuid.dart';

class DeviceRegistrationService {
  DeviceRegistrationService({
    required BackendApi api,
    required SecureStorageService storage,
  }) : _api = api,
       _storage = storage;

  final BackendApi _api;
  final SecureStorageService _storage;
  static const _deviceIdKey = 'imrabo.device_id';

  Future<void> registerCurrentDevice() async {
    var deviceId = await _storage.read(key: _deviceIdKey);
    if (deviceId == null || deviceId.isEmpty) {
      deviceId = const Uuid().v4();
      await _storage.write(key: _deviceIdKey, value: deviceId);
    }

    final info = await DeviceInfoPlugin().deviceInfo;
    final package = await PackageInfo.fromPlatform();
    final platform = switch (defaultTargetPlatform) {
      TargetPlatform.android => 'android',
      TargetPlatform.iOS => 'ios',
      TargetPlatform.macOS => 'macos',
      TargetPlatform.windows => 'windows',
      TargetPlatform.linux => 'linux',
      TargetPlatform.fuchsia => 'fuchsia',
    };
    final model = info.data['model']?.toString();
    final deviceName = (model == null || model.isEmpty)
        ? 'ImRabo $platform device'
        : model;

    await _api.registerDevice({
      'device_id': deviceId,
      'name': deviceName,
      'platform': platform,
      'app_version': package.version,
      'metadata': info.data,
    });
  }
}
