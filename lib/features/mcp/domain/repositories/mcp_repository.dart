import 'package:imrabo/features/mcp/data/datasources/mcp_client.dart';

import '../../data/models/mcp_server.dart';
import '../../data/models/mcp_tool.dart';

abstract interface class McpRepository {
  /// Returns all locally configured MCP servers.
  List<McpServerConfig> getServers();

  /// Returns a server by its local ID.
  McpServerConfig? getServer(String id);

  /// Creates and persists a new MCP server.
  Future<McpServerConfig> createServer({
    required String name,
    required String url,
  });

  /// Saves or updates an MCP server.
  Future<McpServerConfig> saveServer(McpServerConfig server);

  /// Deletes an MCP server and its associated credentials.
  Future<void> deleteServer(String id);

  /// Enables or disables an MCP server.
  Future<McpServerConfig> setServerEnabled(String id, bool enabled);

  /// Saves an authentication token for an MCP server.
  Future<void> setToken(String id, String token);

  /// Returns the authentication token for an MCP server.
  Future<String?> getToken(String id);

  /// Connects to an MCP server.
  Future<void> connect(String id);

  /// Disconnects from an MCP server.
  Future<void> disconnect(String id);

  /// Returns tools exposed by an MCP server.
  Future<List<McpTool>> listTools(String id);

  /// Executes an MCP tool.
  Future<McpToolResult> callTool(
    String id,
    String toolName,
    Map<String, dynamic> arguments,
  );
}
