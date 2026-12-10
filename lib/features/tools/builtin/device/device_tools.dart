import 'package:imrabo/features/tools/builtin/device/device_capability.dart';
import 'package:imrabo/features/tools/config/tool.dart';
import 'package:imrabo/features/tools/config/tool_result.dart';

class DeviceInfoTool implements Tool {
  final DeviceCapability capability;
  const DeviceInfoTool({required this.capability});
  @override
  String get name => 'device_info';
  @override
  String get description =>
      'Get device model, manufacturer, OS, app version, and physical-device status.';
  @override
  Map<String, dynamic> get inputSchema => const {
    'type': 'object',
    'properties': {},
  };
  @override
  Future<ToolResult> execute(Map<String, dynamic> arguments) async {
    return ToolResult.success(await capability.getDeviceInfo());
  }
}

class BatteryStatusTool implements Tool {
  final DeviceCapability capability;
  const BatteryStatusTool({required this.capability});
  @override
  String get name => 'device_battery';
  @override
  String get description => 'Get current battery level and charging state.';
  @override
  Map<String, dynamic> get inputSchema => const {
    'type': 'object',
    'properties': {},
  };
  @override
  Future<ToolResult> execute(Map<String, dynamic> arguments) async {
    return ToolResult.success(await capability.getBatteryStatus());
  }
}

class StorageStatusTool implements Tool {
  final DeviceCapability capability;
  const StorageStatusTool({required this.capability});
  @override
  String get name => 'device_storage';
  @override
  String get description =>
      'Get application storage directory paths and existence.';
  @override
  Map<String, dynamic> get inputSchema => const {
    'type': 'object',
    'properties': {},
  };
  @override
  Future<ToolResult> execute(Map<String, dynamic> arguments) async {
    return ToolResult.success(await capability.getStorageStatus());
  }
}

class DeviceLocaleTool implements Tool {
  final DeviceCapability capability;
  const DeviceLocaleTool({required this.capability});
  @override
  String get name => 'device_locale';
  @override
  String get description => 'Get the device/application locale.';
  @override
  Map<String, dynamic> get inputSchema => const {
    'type': 'object',
    'properties': {},
  };
  @override
  Future<ToolResult> execute(Map<String, dynamic> arguments) async {
    return ToolResult.success({'locale': await capability.getLocale()});
  }
}

class DeviceTimezoneTool implements Tool {
  final DeviceCapability capability;
  const DeviceTimezoneTool({required this.capability});
  @override
  String get name => 'device_timezone';
  @override
  String get description => 'Get the device timezone name.';
  @override
  Map<String, dynamic> get inputSchema => const {
    'type': 'object',
    'properties': {},
  };
  @override
  Future<ToolResult> execute(Map<String, dynamic> arguments) async {
    return ToolResult.success({'timezone': await capability.getTimezone()});
  }
}

class DeviceToolSet {
  final DeviceCapability capability;
  const DeviceToolSet({required this.capability});
  List<Tool> get tools => [
    DeviceInfoTool(capability: capability),
    BatteryStatusTool(capability: capability),
    StorageStatusTool(capability: capability),
    DeviceLocaleTool(capability: capability),
    DeviceTimezoneTool(capability: capability),
  ];
}
