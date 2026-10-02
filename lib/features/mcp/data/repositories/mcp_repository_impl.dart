import 'package:dio/dio.dart';

import '../../domain/repositories/mcp_repository.dart';
import '../datasources/mcp_client.dart';
import '../datasources/mcp_local_data_source.dart';
import '../models/mcp_server.dart';
import '../models/mcp_tool.dart';

class McpRepositoryImpl implements McpRepository {
  final McpLocalDataSource localDataSource;
  final Dio dio;

  final Map<String, McpClient> _clients = {};

  McpRepositoryImpl({
    required this.localDataSource,
    required this.dio,
  });

  @override
  List<McpServerConfig> getServers() {
    return localDataSource.getServers();
  }

  @override
  McpServerConfig? getServer(String id) {
    final servers = localDataSource.getServers();

    for (final server in servers) {
      if (server.id == id) {
        return server;
      }
    }

    return null;
  }

  @override
  Future<McpServerConfig> createServer({
    required String name,
    required String url,
  }) {
    return localDataSource.createServer(
      name: name,
      url: url,
    );
  }

  @override
  Future<McpServerConfig> saveServer(
    McpServerConfig server,
  ) async {
    // If the endpoint changed, the existing client is no longer valid.
    final existing = getServer(server.id);

    if (existing != null &&
        (existing.url != server.url ||
            existing.transport != server.transport)) {
      await disconnect(server.id);
    }

    return localDataSource.saveServer(server);
  }

  @override
  Future<void> deleteServer(String id) async {
    await disconnect(id);
    await localDataSource.deleteServer(id);
  }

  @override
  Future<McpServerConfig> setServerEnabled(
    String id,
    bool enabled,
  ) async {
    final server = getServer(id);

    if (server == null) {
      throw StateError('MCP server not found: $id');
    }

    if (!enabled) {
      await disconnect(id);
    }

    final updated = server.copyWith(
      enabled: enabled,
    );

    return localDataSource.saveServer(updated);
  }

  @override
  Future<void> setToken(
    String id,
    String token,
  ) async {
    final server = getServer(id);

    if (server == null) {
      throw StateError('MCP server not found: $id');
    }

    await disconnect(id);

    await localDataSource.setToken(
      id,
      token,
    );
  }

  @override
  Future<String?> getToken(String id) {
    return localDataSource.getToken(id);
  }

  @override
  Future<void> connect(String id) async {
    final server = getServer(id);

    if (server == null) {
      throw StateError('MCP server not found: $id');
    }

    if (!server.enabled) {
      throw StateError(
        'MCP server "${server.name}" is disabled.',
      );
    }

    final existingClient = _clients[id];

    if (existingClient != null) {
      return;
    }

    final client = await _createClient(server);

    try {
      await client.connect();
      _clients[id] = client;
    } catch (_) {
      await client.disconnect();
      rethrow;
    }
  }

  @override
  Future<void> disconnect(String id) async {
    final client = _clients.remove(id);

    if (client == null) {
      return;
    }

    try {
      await client.disconnect();
    } catch (_) {
      // The client has already been removed from the active registry.
      // Re-throwing is intentionally avoided here so cleanup remains
      // idempotent.
    }
  }

  @override
  Future<List<McpTool>> listTools(String id) async {
    final client = await _getConnectedClient(id);

    return client.listTools();
  }

  @override
  Future<McpToolResult> callTool(
    String id,
    String toolName,
    Map<String, dynamic> arguments,
  ) async {
    final client = await _getConnectedClient(id);

    return client.callTool(
      toolName,
      arguments,
    );
  }

  Future<McpClient> _getConnectedClient(String id) async {
    final existingClient = _clients[id];

    if (existingClient != null) {
      return existingClient;
    }

    await connect(id);

    final connectedClient = _clients[id];

    if (connectedClient == null) {
      throw StateError(
        'MCP server "$id" could not be connected.',
      );
    }

    return connectedClient;
  }

  Future<McpClient> _createClient(
    McpServerConfig server,
  ) async {
    final token = await localDataSource.getToken(server.id);

    switch (server.transport) {
      case 'streamableHttp':
        return McpStreamableHttpClient(
          dio: dio,
          endpoint: server.url,
          token: token,
        );

      default:
        throw UnsupportedError(
          'Unsupported MCP transport: ${server.transport}',
        );
    }
  }
}