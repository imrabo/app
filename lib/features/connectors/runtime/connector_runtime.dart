import 'package:dio/dio.dart';
import 'package:imrabo/core/services/secure_storage/secure_storage_service.dart';
import 'package:imrabo/features/connectors/models/connector_definition.dart';
import 'package:imrabo/features/connectors/models/connector_type.dart';
import 'package:imrabo/features/tools/config/api_connector_tool.dart';
import 'package:imrabo/features/tools/config/tool_registry.dart';

/// Converts validated declarative API connector definitions into normal
/// application tools. Builtins are resolved only from the app-owned registry.
class ConnectorRuntime {
  final ToolRegistry registry;
  final SecureStorageService secureStorage;
  final Dio dio;
  final Map<String, List<String>> _registeredByConnector = {};

  ConnectorRuntime({
    required this.registry,
    required this.secureStorage,
    Dio? dio,
  }) : dio = dio ?? Dio();

  void register(ConnectorDefinition definition) {
    if (definition.type == ConnectorType.mcp) {
      throw ArgumentError('MCP connectors are registered by the MCP runtime.');
    }
    unregister(definition.id);
    final names = <String>[];
    if (definition.type == ConnectorType.api) {
      for (final config in definition.tools) {
        final tool = ApiConnectorTool(
          connectorId: definition.id,
          toolName: '${definition.id}__${config['name'] as String}',
          toolDescription:
              config['description'] as String? ?? definition.description,
          schema: Map<String, dynamic>.from(
            config['inputSchema'] as Map? ??
                const {'type': 'object', 'properties': {}},
          ),
          baseUrl: definition.connection['baseUrl'] as String,
          method: (config['method'] as String).toUpperCase(),
          path: config['path'] as String,
          headers: Map<String, dynamic>.from(
            config['headers'] as Map? ?? const {},
          ),
          queryParams: Map<String, dynamic>.from(
            config['queryParams'] as Map? ?? const {},
          ),
          bodyTemplate: config['body'],
          auth: definition.auth,
          secureStorage: secureStorage,
          dio: dio,
        );
        registry.register(tool);
        names.add(tool.name);
      }
    } else if (definition.type == ConnectorType.builtin) {
      for (final config in definition.tools) {
        final name = config['name'];
        if (name is! String || !registry.contains(name)) {
          throw StateError('Builtin tool is not registered by this app: $name');
        }
        names.add(name);
      }
    }
    _registeredByConnector[definition.id] = names;
  }

  void unregister(String connectorId) {
    final names = <String>{
      ...?_registeredByConnector.remove(connectorId),
      ...registry.all
          .where((tool) => tool.name.startsWith('${connectorId}__'))
          .map((tool) => tool.name),
    };
    for (final name in names) {
      // Builtin tools belong to the app registry and must never be removed
      // when a connector manifest is uninstalled.
      if (name.startsWith('${connectorId}__')) registry.unregister(name);
    }
  }
}
