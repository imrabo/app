abstract interface class McpClient {
  Future<void> connect();

  Future<void> disconnect();

  Future<List<McpTool>> listTools();

  Future<McpToolResult> callTool(
    String name,
    Map<String, dynamic> arguments,
  );
}