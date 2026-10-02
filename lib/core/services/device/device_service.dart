import 'dart:io';

import 'package:battery_plus/battery_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';

abstract interface class DeviceService {
  Future<String> get platform;

  Future<String> get operatingSystemVersion;

  Future<String?> get deviceModel;

  Future<String?> get manufacturer;

  Future<String?> get appVersion;

  Future<bool> get isPhysicalDevice;

  Future<Map<String, dynamic>> getBatteryStatus();

  Future<Map<String, dynamic>> getStorageStatus();

  Future<String> getLocale();

  Future<String> getTimezone();
}

class AppDeviceService implements DeviceService {
  final DeviceInfoPlugin _deviceInfo = DeviceInfoPlugin();
  final Battery _battery = Battery();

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
  Future<String?> get manufacturer async {
    if (defaultTargetPlatform == TargetPlatform.android) {
      final info = await _deviceInfo.androidInfo;
      return info.manufacturer;
    }

    if (defaultTargetPlatform == TargetPlatform.iOS) {
      final info = await _deviceInfo.iosInfo;
      return info.name;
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

  @override
  Future<Map<String, dynamic>> getBatteryStatus() async {
    final level = await _battery.batteryLevel;
    final state = await _battery.batteryState;

    return {
      'level': level,
      'charging': state == BatteryState.charging,
      'state': state.name,
    };
  }

  @override
  Future<Map<String, dynamic>> getStorageStatus() async {
    final documents = await getApplicationDocumentsDirectory();
    final temporary = await getTemporaryDirectory();
    final support = await getApplicationSupportDirectory();

    return {
      'applicationDocuments': _storageSummary(documents),
      'temporary': _storageSummary(temporary),
      'applicationSupport': _storageSummary(support),
    };
  }

  @override
  Future<String> getLocale() async {
    return Intl.getCurrentLocale();
  }

  @override
  Future<String> getTimezone() async {
    final timezone = DateTime.now().timeZoneName;
    return timezone.isNotEmpty ? timezone : 'UTC';
  }

  Map<String, dynamic> _storageSummary(Directory directory) {
    final directoryStat = directory.existsSync();

    return {
      'path': directory.path,
      'exists': directoryStat,
      'type': directoryStat ? 'directory' : 'missing',
    };
  }
}
