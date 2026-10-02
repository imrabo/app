import 'package:imrabo/features/tools/builtin/system/system_capability.dart';
import 'package:imrabo/features/tools/config/tool.dart';
import 'package:imrabo/features/tools/config/tool_result.dart';

class SystemStatusTool implements Tool {
  final SystemCapability capability;
  const SystemStatusTool({required this.capability});
  String get name => 'system_status';
  String get description => 'Get combined platform, locale, timezone, and connectivity status.';
  Map<String, dynamic> get inputSchema => const {'type': 'object', 'properties': {}};
  Future<ToolResult> execute(Map<String, dynamic> a) async {
    return ToolResult.success(await capability.status());
  }
}

class SystemToolSet {
  final SystemCapability capability;
  const SystemToolSet({required this.capability});
  List<Tool> get tools => [SystemStatusTool(capability: capability)];
}
