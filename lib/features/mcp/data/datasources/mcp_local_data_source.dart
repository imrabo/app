import 'dart:convert';

import 'package:imrabo/core/logging/logger.dart';
import 'package:imrabo/core/services/secure_storage/secure_storage_service.dart';
import 'package:imrabo/core/storage/database.dart';
import 'package:imrabo/features/mcp/data/models/mcp_server.dart';
import 'package:uuid/uuid.dart';

class McpLocalDataSource {
  static const String _table = 'mcp_servers';
  static const Uuid _uuid = Uuid();

  final AppDatabase database;
  final SecureStorageService secureStorage;

  const McpLocalDataSource({
    required this.database,
    required this.secureStorage,
  });

  Future<List<McpServerConfig>> getServers() async {
    logger.debug('[MCP:LOCAL] Reading server configurations');

    try {
      final db = await database.database;

      final rows = await db.query(_table, orderBy: 'created_at DESC');

      final servers = rows.map(_serverFromRow).toList();

      logger.info(
        '[MCP:LOCAL] Server configurations loaded',
        metadata: {
          'count': servers.length,
          'enabled': servers.where((server) => server.enabled).length,
        },
      );

      return servers;
    } catch (error, stackTrace) {
      logger.error(
        '[MCP:LOCAL] Failed to load server configurations',
        metadata: {
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );

      rethrow;
    }
  }

  Future<McpServerConfig?> getServer(String id) async {
    logger.debug('[MCP:LOCAL] Fetching server', metadata: {'serverId': id});

    try {
      final db = await database.database;

      final rows = await db.query(
        _table,
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );

      if (rows.isEmpty) {
        logger.warning(
          '[MCP:LOCAL] Server not found',
          metadata: {'serverId': id},
        );

        return null;
      }

      return _serverFromRow(rows.first);
    } catch (error, stackTrace) {
      logger.error(
        '[MCP:LOCAL] Failed to retrieve server',
        metadata: {
          'serverId': id,
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );

      rethrow;
    }
  }

  Future<McpServerConfig> createServer({
    required String name,
    required String url,
  }) async {
    final normalizedName = name.trim();
    final normalizedUrl = url.trim();

    logger.info(
      '[MCP:LOCAL] Creating MCP server',
      metadata: {'name': normalizedName, 'url': normalizedUrl},
    );

    try {
      final now = DateTime.now().toIso8601String();

      final server = McpServerConfig(
        id: _uuid.v4(),
        name: normalizedName,
        transport: 'streamableHttp',
        url: normalizedUrl,
      );

      final db = await database.database;

      await db.insert(_table, {
        'id': server.id,
        'name': server.name,
        'url': server.url,
        'transport': server.transport,
        'enabled': server.enabled ? 1 : 0,
        'metadata': jsonEncode(server.metadata),
        'created_at': now,
        'updated_at': now,
      });

      logger.info(
        '[MCP:LOCAL] Server created successfully',
        metadata: {'serverId': server.id, 'name': server.name},
      );

      return server;
    } catch (error, stackTrace) {
      logger.error(
        '[MCP:LOCAL] Failed to create server',
        metadata: {
          'name': normalizedName,
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );

      rethrow;
    }
  }

  Future<McpServerConfig> saveServer(McpServerConfig server) async {
    logger.info(
      '[MCP:LOCAL] Saving server configuration',
      metadata: {'serverId': server.id, 'name': server.name},
    );

    try {
      final now = DateTime.now().toIso8601String();

      await database.transaction((txn) async {
        final existing = await txn.query(
          _table,
          columns: ['created_at'],
          where: 'id = ?',
          whereArgs: [server.id],
          limit: 1,
        );

        final createdAt = existing.isNotEmpty
            ? existing.first['created_at'] as String
            : now;

        final values = {
          'name': server.name,
          'url': server.url,
          'transport': server.transport,
          'enabled': server.enabled ? 1 : 0,
          'metadata': jsonEncode(server.metadata),
          'created_at': createdAt,
          'updated_at': now,
        };

        if (existing.isEmpty) {
          await txn.insert(_table, {
            'id': server.id,
            ...values,
            'metadata': null,
          });
        } else {
          await txn.update(
            _table,
            values,
            where: 'id = ?',
            whereArgs: [server.id],
          );
        }
      });

      logger.info(
        '[MCP:LOCAL] Server configuration saved',
        metadata: {'serverId': server.id},
      );

      return server;
    } catch (error, stackTrace) {
      logger.error(
        '[MCP:LOCAL] Failed to save server configuration',
        metadata: {
          'serverId': server.id,
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );

      rethrow;
    }
  }

  Future<void> deleteServer(String id) async {
    logger.info('[MCP:LOCAL] Deleting server', metadata: {'serverId': id});

    try {
      final db = await database.database;

      await db.transaction((txn) async {
        await txn.delete(_table, where: 'id = ?', whereArgs: [id]);

        // mcp_tools are deleted automatically through ON DELETE CASCADE.
      });

      await secureStorage.delete(key: _tokenKey(id));

      logger.info(
        '[MCP:LOCAL] Server and authentication token deleted',
        metadata: {'serverId': id},
      );
    } catch (error, stackTrace) {
      logger.error(
        '[MCP:LOCAL] Failed to delete server',
        metadata: {
          'serverId': id,
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );

      rethrow;
    }
  }

  Future<void> setToken(String id, String token) async {
    logger.info(
      '[MCP:LOCAL] Updating authentication token',
      metadata: {'serverId': id},
    );

    try {
      if (token.trim().isEmpty) {
        await secureStorage.delete(key: _tokenKey(id));
      } else {
        await secureStorage.write(key: _tokenKey(id), value: token.trim());
      }

      logger.info(
        '[MCP:LOCAL] Authentication token updated',
        metadata: {'serverId': id, 'available': token.trim().isNotEmpty},
      );
    } catch (error, stackTrace) {
      logger.error(
        '[MCP:LOCAL] Failed to update authentication token',
        metadata: {
          'serverId': id,
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );

      rethrow;
    }
  }

  Future<String?> getToken(String id) async {
    logger.debug(
      '[MCP:LOCAL] Retrieving authentication token',
      metadata: {'serverId': id},
    );

    try {
      final token = await secureStorage.read(key: _tokenKey(id));

      logger.debug(
        '[MCP:LOCAL] Authentication token retrieved',
        metadata: {
          'serverId': id,
          'available': token != null && token.isNotEmpty,
        },
      );

      return token;
    } catch (error, stackTrace) {
      logger.error(
        '[MCP:LOCAL] Failed to retrieve authentication token',
        metadata: {
          'serverId': id,
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );

      rethrow;
    }
  }

  McpServerConfig _serverFromRow(Map<String, Object?> row) {
    return McpServerConfig.fromJson({
      'id': row['id'],
      'name': row['name'],
      'url': row['url'],
      'transport': row['transport'],
      'enabled': row['enabled'] == 1,
      'metadata': _decodeMetadata(row['metadata']),
    });
  }

  Map<String, dynamic> _decodeMetadata(Object? value) {
    if (value == null) return const {};
    try {
      final decoded = jsonDecode(value as String);
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } catch (error) {
      logger.warning(
        '[MCP:LOCAL] Invalid server metadata; using empty metadata',
        metadata: {'error': error.toString()},
      );
    }
    return const {};
  }

  String _tokenKey(String id) => 'mcp_server_token_$id';
}
