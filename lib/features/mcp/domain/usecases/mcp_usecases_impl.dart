import '../../data/datasources/mcp_client.dart';
import '../../data/models/mcp_server.dart';
import '../../data/models/mcp_tool.dart';
import '../repositories/mcp_repository.dart';
import 'mcp_usecases.dart';

/// Default implementation of all MCP use cases.
///
/// This class deliberately depends only on [McpRepository].
/// It does not know about:
///
/// - SharedPreferences
/// - SecureStorage
/// - Dio
/// - MCP HTTP transport
/// - MCP protocol details
/// - repository implementation details
///
/// Those concerns remain below the repository boundary.
class McpUseCasesImpl implements McpUseCases {
  final McpRepository repository;

  const McpUseCasesImpl({required this.repository});

  @override
  Future<List<McpServerConfig>> getServers() {
    return repository.getServers();
  }

  @override
  Future<McpServerConfig?> getServer(String id) {
    return repository.getServer(id);
  }

  @override
  Future<McpServerConfig> createServer({
    required String name,
    required String url,
  }) {
    return repository.createServer(name: name, url: url);
  }

  @override
  Future<McpServerConfig> saveServer(McpServerConfig server) {
    return repository.saveServer(server);
  }

  @override
  Future<void> deleteServer(String id) {
    return repository.deleteServer(id);
  }

  @override
  Future<McpServerConfig> setServerEnabled({
    required String id,
    required bool enabled,
  }) {
    return repository.setServerEnabled(id, enabled);
  }

  @override
  Future<void> setServerToken({required String id, required String token}) {
    return repository.setToken(id, token);
  }

  @override
  Future<String?> getServerToken(String id) {
    return repository.getToken(id);
  }

  @override
  Future<void> connectServer(String id) {
    return repository.connect(id);
  }

  @override
  Future<void> disconnectServer(String id) {
    return repository.disconnect(id);
  }

  @override
  Future<List<McpTool>> listTools(String serverId) {
    return repository.listTools(serverId);
  }

  @override
  Future<McpToolResult> callTool({
    required String serverId,
    required String toolName,
    Map<String, dynamic> arguments = const {},
  }) {
    return repository.callTool(serverId, toolName, arguments);
  }
}
