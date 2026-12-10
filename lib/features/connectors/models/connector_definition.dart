import 'connector_type.dart';

class ConnectorDefinition {
  final String id, name, description, version;
  final ConnectorType type;
  final Map<String, dynamic> connection, auth, configuration;
  final List<Map<String, dynamic>> tools;
  final String? documentation;
  final List<Map<String, dynamic>> permissions;
  const ConnectorDefinition({
    required this.id,
    required this.name,
    required this.description,
    required this.version,
    required this.type,
    this.connection = const {},
    this.auth = const {'type': 'none'},
    this.configuration = const {},
    this.tools = const [],
    this.documentation,
    this.permissions = const [],
  });
  factory ConnectorDefinition.fromJson(Map<String, dynamic> json) {
    final id = json['id'], name = json['name'];
    if (id is! String ||
        id.trim().isEmpty ||
        name is! String ||
        name.trim().isEmpty) {
      throw const FormatException('Connector requires id and name.');
    }
    final type = ConnectorType.parse(json['type'] ?? 'mcp');
    final auth = Map<String, dynamic>.from(
      json['auth'] as Map? ??
          json['authentication'] as Map? ??
          const {'type': 'none'},
    );
    ConnectorAuthType.parse(auth['type']);
    final connection = Map<String, dynamic>.from(
      json['connection'] as Map? ?? const {},
    );
    final tools = (json['tools'] as List? ?? const [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList(growable: false);
    if (type == ConnectorType.mcp) {
      final endpoint = connection['endpoint'] ?? json['endpoint'];
      final transport =
          connection['transport'] ?? json['transport'] ?? 'streamableHttp';
      final uri = endpoint is String ? Uri.tryParse(endpoint) : null;
      if (uri == null ||
          !uri.hasAuthority ||
          !{'http', 'https'}.contains(uri.scheme)) {
        throw const FormatException(
          'MCP requires an absolute HTTP(S) endpoint.',
        );
      }
      if (transport != 'streamableHttp') {
        throw UnsupportedError('Unsupported MCP transport: $transport');
      }
    } else if (type == ConnectorType.api) {
      final baseUrl = connection['baseUrl'];
      final uri = baseUrl is String ? Uri.tryParse(baseUrl) : null;
      if (uri == null ||
          !uri.hasAuthority ||
          !{'http', 'https'}.contains(uri.scheme)) {
        throw const FormatException(
          'API requires an absolute HTTP(S) baseUrl.',
        );
      }
      if (tools.isEmpty) {
        throw const FormatException('API connector must define tools.');
      }
      for (final tool in tools) {
        if (tool['name'] is! String ||
            tool['method'] is! String ||
            tool['path'] is! String) {
          throw const FormatException(
            'API tools require name, method and path.',
          );
        }
      }
    } else if (tools.isEmpty) {
      throw const FormatException(
        'Builtin connector must reference registered tools.',
      );
    }
    final permissionValues = (json['permissions'] as List? ?? const [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList(growable: false);
    return ConnectorDefinition(
      id: id,
      name: name,
      description: json['description'] as String? ?? '',
      version: json['version'] as String? ?? '1.0.0',
      type: type,
      connection: connection,
      auth: auth,
      configuration: Map<String, dynamic>.from(
        json['configuration'] as Map? ?? const {},
      ),
      tools: tools,
      documentation: json['documentation'] as String?,
      permissions: permissionValues,
    );
  }
  Map<String, dynamic> toJson() => {
    'schemaVersion': 1,
    'id': id,
    'name': name,
    'description': description,
    'version': version,
    'type': type.toJson(),
    'connection': connection,
    'auth': auth,
    'configuration': configuration,
    'tools': tools,
    'documentation': documentation,
    'permissions': permissions,
  };
}
