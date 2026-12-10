import 'package:imrabo/features/tools/builtin/core/core_capability.dart';
import 'package:imrabo/features/tools/config/tool.dart';
import 'package:imrabo/features/tools/config/tool_result.dart';

class GetCurrentTimeTool implements Tool {
  final CoreCapability capability;
  const GetCurrentTimeTool({required this.capability});
  @override
  String get name => 'system_current_time';
  @override
  String get description =>
      'Get current local and UTC time plus the device timezone.';
  @override
  Map<String, dynamic> get inputSchema => const {
    'type': 'object',
    'properties': {},
  };
  @override
  Future<ToolResult> execute(Map<String, dynamic> arguments) async {
    return ToolResult.success(await capability.getCurrentTime());
  }
}

class GetAppInfoTool implements Tool {
  final CoreCapability capability;
  const GetAppInfoTool({required this.capability});
  @override
  String get name => 'system_app_info';
  @override
  String get description =>
      'Get ImRabo application, platform, OS, and lifecycle information.';
  @override
  Map<String, dynamic> get inputSchema => const {
    'type': 'object',
    'properties': {},
  };
  @override
  Future<ToolResult> execute(Map<String, dynamic> arguments) async {
    return ToolResult.success(await capability.getAppInfo());
  }
}

class CoreToolSet {
  final CoreCapability capability;
  const CoreToolSet({required this.capability});
  List<Tool> get tools => [
    GetCurrentTimeTool(capability: capability),
    GetAppInfoTool(capability: capability),
  ];
}
