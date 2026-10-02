import '../../data/datasources/mcp_client.dart';
import '../../data/models/mcp_server.dart';
import '../../data/models/mcp_tool.dart';

/// MCP use-case contract.
///
/// This file contains the application-level operations exposed by
/// the MCP feature. Implementations are provided by [McpUseCasesImpl].
abstract interface class McpUseCases {
  /// Returns all configured MCP servers.
  List<McpServerConfig> getServers();

  /// Returns a configured MCP server by ID.
  McpServerConfig? getServer(String id);

  /// Creates a new MCP server configuration.
  Future<McpServerConfig> createServer({
    required String name,
    required String url,
  });

  /// Saves or updates an MCP server configuration.
  Future<McpServerConfig> saveServer(
    McpServerConfig server,
  );

  /// Deletes an MCP server.
  Future<void> deleteServer(String id);

  /// Enables or disables an MCP server.
  Future<McpServerConfig> setServerEnabled({
    required String id,
    required bool enabled,
  });

  /// Stores the authentication token for an MCP server.
  Future<void> setServerToken({
    required String id,
    required String token,
  });

  /// Returns the authentication token for an MCP server.
  Future<String?> getServerToken(String id);

  /// Connects to an MCP server.
  Future<void> connectServer(String id);

  /// Disconnects from an MCP server.
  Future<void> disconnectServer(String id);

  /// Lists tools exposed by an MCP server.
  Future<List<McpTool>> listTools(String serverId);

  /// Executes an MCP tool.
  Future<McpToolResult> callTool({
    required String serverId,
    required String toolName,
    Map<String, dynamic> arguments,
  });
}