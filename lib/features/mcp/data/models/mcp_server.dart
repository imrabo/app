class McpServerConfig {
  final String id;
  final String name;
  final String transport;
  final String? url;
  final Map<String, dynamic> metadata;
  final bool enabled;

  const McpServerConfig({
    required this.id,
    required this.name,
    required this.transport,
    this.url,
    this.metadata = const {},
    this.enabled = true,
  });
}
