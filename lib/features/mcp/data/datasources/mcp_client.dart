import '../models/mcp_tool.dart';

abstract interface class McpClient {
  Future<void> connect();

  Future<void> disconnect();

  Future<List<McpTool>> listTools();

  Future<McpToolResult> callTool(
    String name,
    Map<String, dynamic> arguments,
  );
}

class McpToolResult {
  final bool success;
  final Object? data;
  final String? error;

  const McpToolResult({required this.success, this.data, this.error});
}