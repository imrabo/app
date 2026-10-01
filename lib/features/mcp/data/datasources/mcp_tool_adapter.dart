import 'package:imrabo/features/mcp/data/datasources/mcp_client.dart';
import 'package:imrabo/features/mcp/data/models/mcp_tool.dart';
import 'package:imrabo/features/tools/config/tool.dart';
import 'package:imrabo/features/tools/config/tool_result.dart';

class McpToolAdapter implements Tool {
  final McpClient client;
  final McpTool tool;

  const McpToolAdapter({required this.client, required this.tool});

  @override
  String get name => tool.name;

  @override
  String get description => tool.description;

  @override
  Map<String, dynamic> get inputSchema => tool.inputSchema;

  @override
  Future<ToolResult> execute(Map<String, dynamic> arguments) async {
    final result = await client.callTool(tool.name, arguments);

    if (result.success) {
      return ToolResult.success(result.data);
    }

    return ToolResult.failure(result.error ?? 'MCP tool execution failed.');
  }
}
