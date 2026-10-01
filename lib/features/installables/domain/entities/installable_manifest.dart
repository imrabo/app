class InstallableManifest {
  final String id;
  final String name;
  final String version;
  final String description;
  final List<String> capabilities;
  final List<String> permissions;
  final Map<String, dynamic>? configuration;
  final Map<String, dynamic>? metadata;

  const InstallableManifest({
    required this.id,
    required this.name,
    required this.version,
    required this.description,
    this.capabilities = const [],
    this.permissions = const [],
    this.configuration,
    this.metadata,
  });
}