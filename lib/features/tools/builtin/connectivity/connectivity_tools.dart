import 'package:imrabo/features/tools/builtin/connectivity/connectivity_capability.dart';
import 'package:imrabo/features/tools/config/tool.dart';
import 'package:imrabo/features/tools/config/tool_result.dart';

class ConnectivityStatusTool implements Tool {
  final ConnectivityCapability capability;
  const ConnectivityStatusTool({required this.capability});
  @override
  String get name => 'connectivity_status';
  @override
  String get description =>
      'Get current internet connectivity status and network type.';
  @override
  Map<String, dynamic> get inputSchema => const {
    'type': 'object',
    'properties': {},
  };
  @override
  Future<ToolResult> execute(Map<String, dynamic> arguments) async {
    return ToolResult.success(await capability.getStatus());
  }
}

class ConnectivityToolSet {
  final ConnectivityCapability capability;
  const ConnectivityToolSet({required this.capability});
  List<Tool> get tools => [ConnectivityStatusTool(capability: capability)];
}
