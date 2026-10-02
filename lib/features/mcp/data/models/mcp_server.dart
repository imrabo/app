class McpServerConfig {
  final String id;
  final String name;
  final String transport;
  final String url;
  final Map<String, dynamic> metadata;
  final bool enabled;

  const McpServerConfig({
    required this.id,
    required this.name,
    required this.transport,
    required this.url,
    this.metadata = const {},
    this.enabled = true,
  });

  McpServerConfig copyWith({
    String? name,
    String? transport,
    String? url,
    Map<String, dynamic>? metadata,
    bool? enabled,
  }) {
    return McpServerConfig(
      id: id,
      name: name ?? this.name,
      transport: transport ?? this.transport,
      url: url ?? this.url,
      metadata: metadata ?? this.metadata,
      enabled: enabled ?? this.enabled,
    );
  }

  factory McpServerConfig.fromJson(Map<String, dynamic> json) {
    return McpServerConfig(
      id: json['id'] as String,
      name: json['name'] as String,
      transport: json['transport'] as String? ?? 'streamableHttp',
      url: json['url'] as String,
      metadata: Map<String, dynamic>.from(json['metadata'] as Map? ?? const {}),
      enabled: json['enabled'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'transport': transport,
      'url': url,
      'metadata': metadata,
      'enabled': enabled,
    };
  }
}
