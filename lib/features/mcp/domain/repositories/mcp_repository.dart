import 'package:imrabo/features/mcp/data/datasources/mcp_client.dart';

import '../../data/models/mcp_server.dart';
import '../../data/models/mcp_tool.dart';

abstract interface class McpRepository {
  /// Returns all locally configured MCP server connections.
  Future<List<McpServerConfig>> getServers();

  /// Returns a locally configured MCP server connection by ID.
  Future<McpServerConfig?> getServer(String id);

  /// Creates and persists a new MCP server connection configuration.
  Future<McpServerConfig> createServer({
    required String name,
    required String url,
  });

  /// Saves or updates an MCP server connection configuration.
  Future<McpServerConfig> saveServer(McpServerConfig server);

  /// Deletes an MCP server configuration and its associated credentials.
  Future<void> deleteServer(String id);

  /// Enables or disables an MCP server connection configuration.
  Future<McpServerConfig> setServerEnabled(String id, bool enabled);

  /// Saves an authentication token for an MCP server connection.
  Future<void> setToken(String id, String token);

  /// Retrieves the authentication token for an MCP server connection.
  Future<String?> getToken(String id);

  /// Establishes a client connection to the configured MCP server.
  Future<void> connect(String id);

  /// Disconnects the client from the configured MCP server.
  Future<void> disconnect(String id);

  /// Retrieves tools exposed by the connected MCP server.
  Future<List<McpTool>> listTools(String id);

  /// Executes a tool exposed by the connected MCP server.
  Future<McpToolResult> callTool(
    String id,
    String toolName,
    Map<String, dynamic> arguments,
  );
}
