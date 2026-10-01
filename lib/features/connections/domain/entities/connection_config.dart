class ConnectionConfig {
  final String? endpoint;
  final Map<String, dynamic> parameters;
  final Map<String, dynamic>? metadata;

  const ConnectionConfig({
    this.endpoint,
    this.parameters = const {},
    this.metadata,
  });
}