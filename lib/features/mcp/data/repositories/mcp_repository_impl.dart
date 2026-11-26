import 'package:dio/dio.dart';

import 'package:imrabo/core/logging/logger.dart';

import '../../domain/repositories/mcp_repository.dart';
import '../datasources/mcp_client.dart';
import '../datasources/mcp_local_data_source.dart';
import '../models/mcp_server.dart';
import '../models/mcp_tool.dart';

class McpRepositoryImpl implements McpRepository {
  final McpLocalDataSource localDataSource;
  final Dio dio;

  final Map<String, McpClient> _clients = {};

  McpRepositoryImpl({required this.localDataSource, required this.dio}) {
    logger.info('[MCP] Repository initialized');
  }

  @override
  Future<List<McpServerConfig>> getServers() async {
    logger.debug('[MCP] Fetching all server configurations');

    try {
      final servers = await localDataSource.getServers();

      logger.info(
        '[MCP] Server configurations retrieved',
        metadata: {
          'count': servers.length,
          'enabled': servers.where((server) => server.enabled).length,
          'connected': _clients.length,
        },
      );

      return servers;
    } catch (error, stackTrace) {
      logger.error(
        '[MCP] Failed to retrieve server configurations',
        metadata: {
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );
      rethrow;
    }
  }

  @override
  Future<McpServerConfig?> getServer(String id) async {
    logger.debug(
      '[MCP] Fetching server configuration',
      metadata: {'serverId': id},
    );

    try {
      final server = await localDataSource.getServer(id);

      if (server == null) {
        logger.warning(
          '[MCP] Server configuration not found',
          metadata: {'serverId': id},
        );

        return null;
      }

      logger.debug(
        '[MCP] Server configuration found',
        metadata: {
          'serverId': id,
          'name': server.name,
          'enabled': server.enabled,
          'transport': server.transport,
        },
      );

      return server;
    } catch (error, stackTrace) {
      logger.error(
        '[MCP] Failed to retrieve server configuration',
        metadata: {
          'serverId': id,
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );
      rethrow;
    }
  }

  @override
  Future<McpServerConfig> createServer({
    required String name,
    required String url,
  }) async {
    logger.info(
      '[MCP] Creating server configuration',
      metadata: {'name': name},
    );

    try {
      final server = await localDataSource.createServer(name: name, url: url);

      logger.info(
        '[MCP] Server configuration created successfully',
        metadata: {'serverId': server.id, 'name': server.name},
      );

      return server;
    } catch (error, stackTrace) {
      logger.error(
        '[MCP] Failed to create server configuration',
        metadata: {
          'name': name,
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );
      rethrow;
    }
  }

  @override
  Future<McpServerConfig> saveServer(McpServerConfig server) async {
    logger.info(
      '[MCP] Saving server configuration',
      metadata: {
        'serverId': server.id,
        'name': server.name,
        'transport': server.transport,
        'enabled': server.enabled,
      },
    );

    try {
      final existing = await getServer(server.id);

      if (existing != null &&
          (existing.url != server.url ||
              existing.transport != server.transport)) {
        logger.warning(
          '[MCP] Server endpoint or transport changed; disconnecting client',
          metadata: {
            'serverId': server.id,
            'previousTransport': existing.transport,
            'newTransport': server.transport,
            'urlChanged': existing.url != server.url,
          },
        );

        await disconnect(server.id);
      }

      if (existing != null && existing.enabled && !server.enabled) {
        await disconnect(server.id);
      }

      final savedServer = await localDataSource.saveServer(server);

      logger.info(
        '[MCP] Server configuration saved successfully',
        metadata: {'serverId': savedServer.id, 'name': savedServer.name},
      );

      return savedServer;
    } catch (error, stackTrace) {
      logger.error(
        '[MCP] Failed to save server configuration',
        metadata: {
          'serverId': server.id,
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );
      rethrow;
    }
  }

  @override
  Future<void> deleteServer(String id) async {
    logger.info(
      '[MCP] Deleting server configuration',
      metadata: {'serverId': id},
    );

    try {
      await disconnect(id);
      await localDataSource.deleteServer(id);

      logger.info(
        '[MCP] Server configuration deleted successfully',
        metadata: {'serverId': id},
      );
    } catch (error, stackTrace) {
      logger.error(
        '[MCP] Failed to delete server configuration',
        metadata: {
          'serverId': id,
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );
      rethrow;
    }
  }

  @override
  Future<McpServerConfig> setServerEnabled(String id, bool enabled) async {
    logger.info(
      '[MCP] Updating server enabled state',
      metadata: {'serverId': id, 'enabled': enabled},
    );

    try {
      final server = await getServer(id);

      if (server == null) {
        logger.warning(
          '[MCP] Cannot update enabled state: server not found',
          metadata: {'serverId': id},
        );

        throw StateError('MCP server not found: $id');
      }

      if (!enabled) {
        await disconnect(id);
      }

      final updated = server.copyWith(enabled: enabled);

      final savedServer = await localDataSource.saveServer(updated);

      logger.info(
        '[MCP] Server enabled state updated',
        metadata: {'serverId': id, 'enabled': enabled},
      );

      return savedServer;
    } catch (error, stackTrace) {
      logger.error(
        '[MCP] Failed to update server enabled state',
        metadata: {
          'serverId': id,
          'enabled': enabled,
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );
      rethrow;
    }
  }

  @override
  Future<void> setToken(String id, String token) async {
    logger.info(
      '[MCP] Updating server authentication token',
      metadata: {'serverId': id},
    );

    try {
      final server = await getServer(id);

      if (server == null) {
        logger.warning(
          '[MCP] Cannot update token: server not found',
          metadata: {'serverId': id},
        );

        throw StateError('MCP server not found: $id');
      }

      await disconnect(id);

      await localDataSource.setToken(id, token);

      logger.info(
        '[MCP] Server authentication token updated',
        metadata: {'serverId': id},
      );
    } catch (error, stackTrace) {
      logger.error(
        '[MCP] Failed to update server authentication token',
        metadata: {
          'serverId': id,
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );
      rethrow;
    }
  }

  @override
  Future<String?> getToken(String id) async {
    logger.debug(
      '[MCP] Retrieving server authentication token',
      metadata: {'serverId': id},
    );

    try {
      final token = await localDataSource.getToken(id);

      logger.debug(
        '[MCP] Authentication token retrieval completed',
        metadata: {
          'serverId': id,
          'tokenAvailable': token != null && token.isNotEmpty,
        },
      );

      return token;
    } catch (error, stackTrace) {
      logger.error(
        '[MCP] Failed to retrieve authentication token',
        metadata: {
          'serverId': id,
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );
      rethrow;
    }
  }

  @override
  Future<void> connect(String id) async {
    logger.info('[MCP] Connection requested', metadata: {'serverId': id});

    try {
      final server = await getServer(id);

      if (server == null) {
        throw StateError('MCP server not found: $id');
      }

      if (!server.enabled) {
        throw StateError('MCP server "${server.name}" is disabled.');
      }

      final existingClient = _clients[id];

      if (existingClient != null) {
        logger.debug(
          '[MCP] Server already connected',
          metadata: {'serverId': id},
        );
        return;
      }

      final client = await _createClient(server);

      logger.debug(
        '[MCP] Establishing client connection',
        metadata: {
          'serverId': id,
          'name': server.name,
          'transport': server.transport,
        },
      );

      try {
        await client.connect();

        _clients[id] = client;

        logger.info(
          '[MCP] Server connected successfully',
          metadata: {
            'serverId': id,
            'name': server.name,
            'transport': server.transport,
            'activeConnections': _clients.length,
          },
        );
      } catch (error, stackTrace) {
        logger.error(
          '[MCP] Client connection failed',
          metadata: {
            'serverId': id,
            'error': error.toString(),
            'stackTrace': stackTrace.toString(),
          },
        );

        try {
          await client.disconnect();
        } catch (cleanupError) {
          logger.warning(
            '[MCP] Failed to clean up connection client',
            metadata: {'serverId': id, 'error': cleanupError.toString()},
          );
        }

        rethrow;
      }
    } catch (error, stackTrace) {
      logger.error(
        '[MCP] Connection operation failed',
        metadata: {
          'serverId': id,
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );
      rethrow;
    }
  }

  @override
  Future<void> disconnect(String id) async {
    logger.info('[MCP] Disconnection requested', metadata: {'serverId': id});

    final client = _clients.remove(id);

    if (client == null) {
      logger.debug('[MCP] No active client found', metadata: {'serverId': id});
      return;
    }

    try {
      await client.disconnect();

      logger.info(
        '[MCP] Server disconnected successfully',
        metadata: {'serverId': id, 'activeConnections': _clients.length},
      );
    } catch (error, stackTrace) {
      logger.warning(
        '[MCP] Client disconnection failed',
        metadata: {
          'serverId': id,
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );
    }
  }

  @override
  Future<List<McpTool>> listTools(String id) async {
    logger.info('[MCP] Fetching available tools', metadata: {'serverId': id});

    try {
      final client = await _getConnectedClient(id);

      final tools = await client.listTools();

      logger.info(
        '[MCP] Available tools retrieved successfully',
        metadata: {
          'serverId': id,
          'count': tools.length,
          'toolNames': tools.map((tool) => tool.name).toList(),
        },
      );

      return tools;
    } catch (error, stackTrace) {
      logger.error(
        '[MCP] Failed to retrieve available tools',
        metadata: {
          'serverId': id,
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );
      rethrow;
    }
  }

  @override
  Future<McpToolResult> callTool(
    String id,
    String toolName,
    Map<String, dynamic> arguments,
  ) async {
    logger.info(
      '[MCP] Tool execution requested',
      metadata: {
        'serverId': id,
        'toolName': toolName,
        'argumentCount': arguments.length,
        'argumentKeys': arguments.keys.toList(),
      },
    );

    final stopwatch = Stopwatch()..start();

    try {
      final client = await _getConnectedClient(id);

      final result = await client.callTool(toolName, arguments);

      stopwatch.stop();

      logger.info(
        '[MCP] Tool execution completed',
        metadata: {
          'serverId': id,
          'toolName': toolName,
          'durationMs': stopwatch.elapsedMilliseconds,
        },
      );

      return result;
    } catch (error, stackTrace) {
      stopwatch.stop();

      logger.error(
        '[MCP] Tool execution failed',
        metadata: {
          'serverId': id,
          'toolName': toolName,
          'durationMs': stopwatch.elapsedMilliseconds,
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );
      rethrow;
    }
  }

  Future<McpClient> _getConnectedClient(String id) async {
    logger.debug(
      '[MCP] Resolving connected client',
      metadata: {'serverId': id},
    );

    final existingClient = _clients[id];

    if (existingClient != null) {
      return existingClient;
    }

    logger.info(
      '[MCP] No active client found; initiating connection',
      metadata: {'serverId': id},
    );

    await connect(id);

    final connectedClient = _clients[id];

    if (connectedClient == null) {
      throw StateError('MCP server "$id" could not be connected.');
    }

    return connectedClient;
  }

  Future<McpClient> _createClient(McpServerConfig server) async {
    logger.debug(
      '[MCP] Creating MCP client',
      metadata: {
        'serverId': server.id,
        'name': server.name,
        'transport': server.transport,
      },
    );

    try {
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
    } catch (error, stackTrace) {
      logger.error(
        '[MCP] Failed to create MCP client',
        metadata: {
          'serverId': server.id,
          'transport': server.transport,
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );
      rethrow;
    }
  }
}
