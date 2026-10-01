import 'package:flutter/foundation.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';

abstract interface class DeviceService {
  Future<String> get platform;

  Future<String> get operatingSystemVersion;

  Future<String?> get deviceModel;

  Future<String?> get appVersion;

  Future<bool> get isPhysicalDevice;
}

class AppDeviceService implements DeviceService {
  final DeviceInfoPlugin _deviceInfo = DeviceInfoPlugin();

  @override
  Future<String> get platform async {
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => 'android',
      TargetPlatform.iOS => 'ios',
      _ => 'unknown',
    };
  }

  @override
  Future<String> get operatingSystemVersion async {
    final platform = defaultTargetPlatform;

    if (platform == TargetPlatform.android) {
      final info = await _deviceInfo.androidInfo;
      return info.version.release;
    }

    if (platform == TargetPlatform.iOS) {
      final info = await _deviceInfo.iosInfo;
      return info.systemVersion;
    }

    return 'unknown';
  }

  @override
  Future<String?> get deviceModel async {
    if (defaultTargetPlatform == TargetPlatform.android) {
      final info = await _deviceInfo.androidInfo;
      return info.model;
    }

    if (defaultTargetPlatform == TargetPlatform.iOS) {
      final info = await _deviceInfo.iosInfo;
      return info.utsname.machine;
    }

    return null;
  }

  @override
  Future<String?> get appVersion async {
    final info = await PackageInfo.fromPlatform();

    return '${info.version}+${info.buildNumber}';
  }

  @override
  Future<bool> get isPhysicalDevice async {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return (await _deviceInfo.androidInfo).isPhysicalDevice;
    }

    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return (await _deviceInfo.iosInfo).isPhysicalDevice;
    }

    return false;
  }
}
