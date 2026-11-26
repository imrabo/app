class ConnectorCatalogEntry {
  final String id;
  final String name;
  final String description;
  final String category;
  final String version;
  final String manifestPath;

  const ConnectorCatalogEntry({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.version,
    required this.manifestPath,
  });

  factory ConnectorCatalogEntry.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['name'];
    final manifest = json['manifest'];
    if (id is! String || id.trim().isEmpty ||
        name is! String || name.trim().isEmpty ||
        manifest is! String || manifest.trim().isEmpty) {
      throw const FormatException('Connector catalog entry is missing id, name, or manifest.');
    }
    return ConnectorCatalogEntry(
      id: id,
      name: name,
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? 'Other',
      version: json['version'] as String? ?? '1.0.0',
      manifestPath: manifest,
    );
  }
}

class ConnectorManifest {
  final String id;
  final String name;
  final String description;
  final String version;
  final String endpoint;
  final String transport;
  final String authType;

  const ConnectorManifest({
    required this.id,
    required this.name,
    required this.description,
    required this.version,
    required this.endpoint,
    required this.transport,
    required this.authType,
  });

  factory ConnectorManifest.fromJson(Map<String, dynamic> json) {
    final endpoint = json['endpoint'];
    final uri = endpoint is String ? Uri.tryParse(endpoint) : null;
    final transport = json['transport'] as String? ?? 'streamableHttp';
    final auth = json['authentication'] as Map? ?? const {};
    final authType = auth['type'] as String? ?? 'none';
    if (uri == null || !uri.hasAuthority || uri.host.isEmpty ||
        !{'http', 'https'}.contains(uri.scheme)) {
      throw const FormatException('Connector manifest has an invalid HTTP(S) endpoint.');
    }
    if (transport != 'streamableHttp') {
      throw UnsupportedError('Unsupported connector transport: $transport');
    }
    if (!{'none', 'bearer'}.contains(authType)) {
      throw UnsupportedError('Unsupported connector authentication: $authType');
    }
    return ConnectorManifest(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      version: json['version'] as String? ?? '1.0.0',
      endpoint: endpoint as String,
      transport: transport,
      authType: authType,
    );
  }
}
