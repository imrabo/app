import 'package:imrabo/features/tools/builtin/device/device_capability.dart';
import 'package:imrabo/features/tools/config/tool.dart';
import 'package:imrabo/features/tools/config/tool_result.dart';

class DeviceInfoTool implements Tool {
  final DeviceCapability capability;
  const DeviceInfoTool({required this.capability});
  String get name => 'device_info';
  String get description => 'Get device model, manufacturer, OS, app version, and physical-device status.';
  Map<String, dynamic> get inputSchema => const {'type': 'object', 'properties': {}};
  Future<ToolResult> execute(Map<String, dynamic> arguments) async {
    return ToolResult.success(await capability.getDeviceInfo());
  }
}

class BatteryStatusTool implements Tool {
  final DeviceCapability capability;
  const BatteryStatusTool({required this.capability});
  String get name => 'device_battery';
  String get description => 'Get current battery level and charging state.';
  Map<String, dynamic> get inputSchema => const {'type': 'object', 'properties': {}};
  Future<ToolResult> execute(Map<String, dynamic> arguments) async {
    return ToolResult.success(await capability.getBatteryStatus());
  }
}

class StorageStatusTool implements Tool {
  final DeviceCapability capability;
  const StorageStatusTool({required this.capability});
  String get name => 'device_storage';
  String get description => 'Get application storage directory paths and existence.';
  Map<String, dynamic> get inputSchema => const {'type': 'object', 'properties': {}};
  Future<ToolResult> execute(Map<String, dynamic> arguments) async {
    return ToolResult.success(await capability.getStorageStatus());
  }
}

class DeviceLocaleTool implements Tool {
  final DeviceCapability capability;
  const DeviceLocaleTool({required this.capability});
  String get name => 'device_locale';
  String get description => 'Get the device/application locale.';
  Map<String, dynamic> get inputSchema => const {'type': 'object', 'properties': {}};
  Future<ToolResult> execute(Map<String, dynamic> arguments) async {
    return ToolResult.success({'locale': await capability.getLocale()});
  }
}

class DeviceTimezoneTool implements Tool {
  final DeviceCapability capability;
  const DeviceTimezoneTool({required this.capability});
  String get name => 'device_timezone';
  String get description => 'Get the device timezone name.';
  Map<String, dynamic> get inputSchema => const {'type': 'object', 'properties': {}};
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
