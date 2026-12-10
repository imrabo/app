import 'dart:convert';

import 'package:imrabo/core/services/secure_storage/secure_storage_service.dart';
import 'package:imrabo/core/storage/database.dart';
import 'package:imrabo/features/connectors/models/connector_definition.dart';
import 'package:imrabo/features/connectors/runtime/connector_runtime.dart';
import 'package:imrabo/features/mcp/data/datasources/connector_catalog_data_source.dart';
import 'package:imrabo/features/mcp/data/models/connector_catalog_entry.dart';
import 'package:imrabo/features/mcp/domain/usecases/mcp_usecases.dart';
import 'package:imrabo/features/tools/config/tool_registry.dart';

class InstalledConnector {
  final String id, name, type, version;
  final String? runtimeId;
  final bool enabled;
  const InstalledConnector({
    required this.id,
    required this.name,
    required this.type,
    required this.version,
    required this.enabled,
    this.runtimeId,
  });
}

/// Owns the local install lifecycle for all three connector execution types.
/// Secrets are written only to secure storage; the SQLite config stores manifests
/// and non-secret metadata only.
class ConnectorInstallService {
  final ConnectorCatalogDataSource catalog;
  final AppDatabase database;
  final SecureStorageService secureStorage;
  final McpUseCases mcp;
  final ToolRegistry toolRegistry;
  late final ConnectorRuntime runtime;

  ConnectorInstallService({
    required this.catalog,
    required this.database,
    required this.secureStorage,
    required this.mcp,
    required this.toolRegistry,
  }) {
    runtime = ConnectorRuntime(
      registry: toolRegistry,
      secureStorage: secureStorage,
    );
  }

  Future<List<ConnectorCatalogEntry>> getCatalog() => catalog.getConnectors();

  /// Re-register declarative API tools after process restart.
  Future<void> restoreInstalled() async {
    final db = await database.database;
    final rows = await db.query(
      'connections',
      where: 'type = ? AND status = ?',
      whereArgs: ['connector', 'active'],
    );
    for (final row in rows) {
      try {
        final config =
            jsonDecode(row['config'] as String) as Map<String, dynamic>;
        final manifest = Map<String, dynamic>.from(config['manifest'] as Map);
        final definition = ConnectorDefinition.fromJson(manifest);
        if (definition.type.name != 'mcp') runtime.register(definition);
      } catch (_) {
        // An invalid old or tampered manifest remains visible in local storage
        // but must not prevent app startup or other connectors from restoring.
      }
    }
  }

  Future<ConnectorManifest> getManifest(ConnectorCatalogEntry entry) =>
      catalog.getManifest(entry);

  Future<List<InstalledConnector>> installed() async {
    final result = <InstalledConnector>[];
    final servers = await mcp.getServers();
    for (final server in servers) {
      final metadata = server.metadata['catalog'];
      if (metadata is! Map || metadata['connectorId'] is! String) continue;
      result.add(
        InstalledConnector(
          id: metadata['connectorId'] as String,
          name: server.name,
          type: 'mcp',
          version: metadata['version']?.toString() ?? '1.0.0',
          enabled: server.enabled,
          runtimeId: server.id,
        ),
      );
    }
    final db = await database.database;
    final rows = await db.query(
      'connections',
      where: 'type = ?',
      whereArgs: ['connector'],
    );
    for (final row in rows) {
      final config =
          jsonDecode(row['config'] as String) as Map<String, dynamic>;
      final manifest = Map<String, dynamic>.from(
        config['manifest'] as Map? ?? const {},
      );
      result.add(
        InstalledConnector(
          id: row['id'] as String,
          name: row['name'] as String,
          type: manifest['type'] as String? ?? 'api',
          version: manifest['version'] as String? ?? '1.0.0',
          enabled: (row['status'] as String? ?? 'active') == 'active',
        ),
      );
    }
    return result;
  }

  Future<InstalledConnector?> findInstalled(String id) async {
    for (final value in await installed()) {
      if (value.id == id) return value;
    }
    return null;
  }

  Future<void> install(
    ConnectorManifest manifest,
    Map<String, String> credentials,
  ) async {
    if (await findInstalled(manifest.id) != null) {
      throw StateError('${manifest.name} is already installed.');
    }
    final definition = ConnectorDefinition.fromJson({
      'schemaVersion': 1,
      'id': manifest.id,
      'name': manifest.name,
      'description': manifest.description,
      'version': manifest.version,
      'type': manifest.connectorType,
      'connection': manifest.connection.isNotEmpty
          ? manifest.connection
          : {'endpoint': manifest.endpoint, 'transport': manifest.transport},
      'auth': manifest.auth,
      'configuration': manifest.configuration,
      'tools': manifest.tools,
      'documentation': manifest.documentation,
      'permissions': manifest.permissions,
    });
    _validateCredentialInput(manifest, credentials);
    if (manifest.authType == 'oauth2') {
      throw UnsupportedError(
        'OAuth2 connector installation is not yet available; use a connector with bearer, apiKey, basic or custom authentication.',
      );
    }
    final savedKeys = <String>[];
    String? createdMcpServerId;
    try {
      if (manifest.connectorType == 'mcp') {
        final authType = manifest.authType;
        if (!{'none', 'bearer'}.contains(authType)) {
          throw UnsupportedError(
            'MCP currently supports none and bearer authentication only.',
          );
        }
        final server = await mcp.createServer(
          name: manifest.name,
          url: manifest.endpoint,
        );
        createdMcpServerId = server.id;
        await mcp.saveServer(
          server.copyWith(
            metadata: {
              'connectorType': 'mcp',
              'catalog': {
                'connectorId': manifest.id,
                'version': manifest.version,
                'description': manifest.description,
                'source': ConnectorCatalogDataSource.registryUrl,
              },
            },
          ),
        );
        if (authType == 'bearer') {
          final ref = manifest.auth['secretRef']?.toString() ?? manifest.id;
          final token = credentials[ref];
          if (token == null || token.isEmpty) {
            throw StateError('A bearer token is required.');
          }
          await mcp.setServerToken(id: server.id, token: token);
        }
      } else {
        for (final entry in _credentialFields(manifest)) {
          final key = entry['key']!.toString();
          final value = credentials[key];
          if (value != null && value.isNotEmpty) {
            await secureStorage.write(
              key: 'connector_secret_$key',
              value: value,
            );
            savedKeys.add(key);
          }
        }
        final db = await database.database;
        await db.insert('connections', {
          'id': manifest.id,
          'name': manifest.name,
          'type': 'connector',
          'status': 'active',
          'config': jsonEncode({'manifest': definition.toJson()}),
          'metadata': jsonEncode({
            'version': manifest.version,
            'source': ConnectorCatalogDataSource.registryUrl,
          }),
          'created_at': DateTime.now().toUtc().toIso8601String(),
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        });
        runtime.register(definition);
      }
    } catch (_) {
      runtime.unregister(manifest.id);
      if (createdMcpServerId != null) {
        try {
          await mcp.deleteServer(createdMcpServerId);
        } catch (_) {
          /* best-effort rollback */
        }
      }
      if (manifest.connectorType != 'mcp') {
        final db = await database.database;
        await db.delete(
          'connections',
          where: 'id = ? AND type = ?',
          whereArgs: [manifest.id, 'connector'],
        );
      }
      for (final key in savedKeys) {
        await secureStorage.delete(key: 'connector_secret_$key');
      }
      rethrow;
    }
  }

  Future<void> setEnabled(String id, bool enabled) async {
    final item = await findInstalled(id);
    if (item == null) throw StateError('Connector is not installed: $id');
    if (item.type == 'mcp') {
      await mcp.setServerEnabled(id: item.runtimeId!, enabled: enabled);
      return;
    }
    final db = await database.database;
    final rows = await db.query(
      'connections',
      where: 'id = ? AND type = ?',
      whereArgs: [id, 'connector'],
      limit: 1,
    );
    if (rows.isEmpty) {
      throw StateError('Connector configuration is missing: $id');
    }
    final config =
        jsonDecode(rows.first['config'] as String) as Map<String, dynamic>;
    final manifest = Map<String, dynamic>.from(config['manifest'] as Map);
    if (enabled) {
      runtime.register(ConnectorDefinition.fromJson(manifest));
    } else {
      runtime.unregister(id);
    }
    await db.update(
      'connections',
      {
        'status': enabled ? 'active' : 'disabled',
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      where: 'id = ? AND type = ?',
      whereArgs: [id, 'connector'],
    );
  }

  Future<void> uninstall(String id) async {
    final item = await findInstalled(id);
    if (item == null) return;
    if (item.type == 'mcp') {
      await mcp.deleteServer(item.runtimeId!);
      return;
    }
    runtime.unregister(id);
    final db = await database.database;
    final rows = await db.query(
      'connections',
      where: 'id = ? AND type = ?',
      whereArgs: [id, 'connector'],
      limit: 1,
    );
    if (rows.isNotEmpty) {
      final config =
          jsonDecode(rows.first['config'] as String) as Map<String, dynamic>;
      final manifest = Map<String, dynamic>.from(config['manifest'] as Map);
      for (final field in _credentialFieldsFromMap(manifest)) {
        await secureStorage.delete(key: 'connector_secret_${field['key']}');
      }
    }
    await db.delete(
      'connections',
      where: 'id = ? AND type = ?',
      whereArgs: [id, 'connector'],
    );
  }

  List<Map<String, dynamic>> credentialFields(ConnectorManifest manifest) =>
      _credentialFields(manifest);

  List<Map<String, dynamic>> _credentialFields(ConnectorManifest manifest) {
    final raw = manifest.configuration['credentialFields'];
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }
    if (manifest.authType == 'none') return const [];
    final ref =
        manifest.auth['secretRef']?.toString() ??
        (manifest.connectorType == 'mcp' ? manifest.id : '');
    if (ref.isEmpty) return const [];
    return [
      {
        'key': ref,
        'label': manifest.connectorType == 'mcp'
            ? 'Bearer token'
            : 'Authentication credential',
        'required': true,
        'type': 'secret',
      },
    ];
  }

  List<Map<String, dynamic>> _credentialFieldsFromMap(
    Map<String, dynamic> manifest,
  ) {
    final config = Map<String, dynamic>.from(
      manifest['configuration'] as Map? ?? const {},
    );
    final raw = config['credentialFields'];
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }
    final auth = Map<String, dynamic>.from(
      manifest['auth'] as Map? ?? const {},
    );
    final ref = auth['secretRef']?.toString();
    return ref == null || ref.isEmpty
        ? const []
        : [
            {'key': ref},
          ];
  }

  void _validateCredentialInput(
    ConnectorManifest manifest,
    Map<String, String> values,
  ) {
    if (manifest.connectorType != 'mcp' &&
        {'bearer', 'apiKey', 'basic'}.contains(manifest.authType) &&
        (manifest.auth['secretRef']?.toString().trim().isEmpty ?? true)) {
      throw const FormatException(
        'Authenticated connector manifests must declare auth.secretRef.',
      );
    }
    for (final field in _credentialFields(manifest)) {
      final key = field['key']?.toString();
      if (key == null || key.isEmpty) {
        throw const FormatException('Credential field is missing its key.');
      }
      if (field['required'] == true && (values[key]?.trim().isEmpty ?? true)) {
        throw FormatException('${field['label'] ?? key} is required.');
      }
    }
  }
}
