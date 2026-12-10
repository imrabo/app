import 'package:imrabo/features/connectors/models/connector_definition.dart';

class ConnectorCatalogEntry {
  final String id, name, description, category, version, manifestPath, type;
  const ConnectorCatalogEntry({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.version,
    required this.manifestPath,
    this.type = 'mcp',
  });

  factory ConnectorCatalogEntry.fromJson(Map<String, dynamic> json) {
    final id = json['id'], name = json['name'], manifest = json['manifest'];
    if (id is! String ||
        id.trim().isEmpty ||
        name is! String ||
        name.trim().isEmpty ||
        manifest is! String ||
        manifest.trim().isEmpty) {
      throw const FormatException(
        'Connector catalog entry is missing id, name, or manifest.',
      );
    }
    final type =
        json['type'] as String? ?? (id.endsWith('-search') ? 'api' : 'mcp');
    if (!{'mcp', 'api', 'builtin'}.contains(type)) {
      throw FormatException('Unsupported connector type in registry: $type');
    }
    return ConnectorCatalogEntry(
      id: id,
      name: name,
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? 'Other',
      version: json['version'] as String? ?? '1.0.0',
      manifestPath: manifest,
      type: type,
    );
  }
}

/// Backward-compatible wrapper for the existing MCP marketplace installer.
class ConnectorManifest {
  final String id, name, description, version, endpoint, transport, authType;
  final String connectorType;
  final Map<String, dynamic> auth;
  final Map<String, dynamic> connection;
  final Map<String, dynamic> configuration;
  final List<Map<String, dynamic>> tools;
  final String? documentation;
  final List<Map<String, dynamic>> permissions;

  const ConnectorManifest({
    required this.id,
    required this.name,
    required this.description,
    required this.version,
    required this.endpoint,
    required this.transport,
    required this.authType,
    this.connectorType = 'mcp',
    this.auth = const {'type': 'none'},
    this.connection = const {},
    this.configuration = const {},
    this.tools = const [],
    this.documentation,
    this.permissions = const [],
  });

  factory ConnectorManifest.fromJson(Map<String, dynamic> json) {
    final definition = ConnectorDefinition.fromJson(json);
    final endpoint =
        definition.connection['endpoint'] ?? json['endpoint'] ?? '';
    final transport =
        definition.connection['transport'] ??
        json['transport'] ??
        'streamableHttp';
    return ConnectorManifest(
      id: definition.id,
      name: definition.name,
      description: definition.description,
      version: definition.version,
      endpoint: endpoint.toString(),
      transport: transport.toString(),
      authType: definition.auth['type'] as String? ?? 'none',
      connectorType: definition.type.name,
      auth: definition.auth,
      connection: definition.connection,
      configuration: definition.configuration,
      tools: definition.tools,
      documentation: definition.documentation,
      permissions: definition.permissions,
    );
  }
}
