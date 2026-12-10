import 'dart:convert';

class SubAgentDefinition {
  static const int currentSchemaVersion = 1;
  final String id,
      name,
      description,
      instructions,
      llmMode,
      memoryMode,
      version;
  final List<String> requiredConnectorIds,
      optionalConnectorIds,
      builtinDependencies;
  final bool marketplaceManaged;
  final String? catalogId;
  final String? llmProfileId;
  final List<String> capabilities, mcpServerIds, allowedActions;
  final int maxIterations, timeoutSeconds, maxDelegationDepth, schemaVersion;
  final bool enabled;
  final DateTime createdAt, updatedAt;

  const SubAgentDefinition({
    required this.id,
    required this.name,
    required this.description,
    required this.instructions,
    this.llmMode = 'inherit',
    this.llmProfileId,
    this.version = '1.0.0',
    this.requiredConnectorIds = const [],
    this.optionalConnectorIds = const [],
    this.builtinDependencies = const [],
    this.marketplaceManaged = false,
    this.catalogId,
    this.capabilities = const [],
    this.mcpServerIds = const [],
    this.memoryMode = 'hybrid',
    this.maxIterations = 15,
    this.timeoutSeconds = 120,
    this.maxDelegationDepth = 0,
    this.allowedActions = const [],
    this.enabled = true,
    this.schemaVersion = currentSchemaVersion,
    required this.createdAt,
    required this.updatedAt,
  });

  factory SubAgentDefinition.create({
    required String id,
    required String name,
    required String description,
    required String instructions,
    List<String> capabilities = const [],
  }) {
    final now = DateTime.now().toUtc();
    return SubAgentDefinition(
      id: id,
      name: name,
      description: description,
      instructions: instructions,
      capabilities: capabilities,
      createdAt: now,
      updatedAt: now,
    );
  }

  SubAgentDefinition copyWith({
    bool? enabled,
    String? name,
    String? description,
    String? instructions,
    List<String>? capabilities,
  }) => SubAgentDefinition(
    id: id,
    name: name ?? this.name,
    description: description ?? this.description,
    instructions: instructions ?? this.instructions,
    llmMode: llmMode,
    llmProfileId: llmProfileId,
    capabilities: capabilities ?? this.capabilities,
    mcpServerIds: mcpServerIds,
    memoryMode: memoryMode,
    version: version,
    requiredConnectorIds: requiredConnectorIds,
    optionalConnectorIds: optionalConnectorIds,
    builtinDependencies: builtinDependencies,
    marketplaceManaged: marketplaceManaged,
    catalogId: catalogId,
    maxIterations: maxIterations,
    timeoutSeconds: timeoutSeconds,
    maxDelegationDepth: maxDelegationDepth,
    allowedActions: allowedActions,
    enabled: enabled ?? this.enabled,
    schemaVersion: schemaVersion,
    createdAt: createdAt,
    updatedAt: DateTime.now().toUtc(),
  );

  factory SubAgentDefinition.fromJson(Map<String, dynamic> json) {
    final version = json['schema_version'] as int? ?? 1;
    if (version != 1) {
      throw FormatException('Unsupported schema version: $version');
    }
    String requiredString(String key) {
      final value = json[key];
      if (value is! String || value.trim().isEmpty) {
        throw FormatException('Missing $key');
      }
      return value.trim();
    }

    List<String> strings(dynamic value) {
      if (value == null) return const [];
      if (value is! List || value.any((v) => v is! String)) {
        throw const FormatException('Expected string array');
      }
      return value
          .map((v) => (v as String).trim())
          .where((v) => v.isNotEmpty)
          .toSet()
          .toList();
    }

    final llm = Map<String, dynamic>.from(json['llm'] as Map? ?? const {});
    final memory = Map<String, dynamic>.from(
      json['memory'] as Map? ?? const {},
    );
    final execution = Map<String, dynamic>.from(
      json['execution'] as Map? ?? const {},
    );
    final permissions = Map<String, dynamic>.from(
      json['permissions'] as Map? ?? const {},
    );
    final dependencies = Map<String, dynamic>.from(
      json['dependencies'] as Map? ?? const {},
    );
    final connectorDependencies =
        dependencies['connectors'] as List? ?? const [];
    final requiredConnectors = <String>[];
    final optionalConnectors = <String>[];
    for (final raw in connectorDependencies) {
      if (raw is! Map ||
          raw['id'] is! String ||
          (raw['id'] as String).trim().isEmpty) {
        throw const FormatException(
          'dependencies.connectors entries require an id.',
        );
      }
      final id = (raw['id'] as String).trim();
      if (raw['required'] == true) {
        requiredConnectors.add(id);
      } else {
        optionalConnectors.add(id);
      }
    }
    final builtinDependencies = strings(dependencies['builtin']);
    final iterations = execution['max_iterations'] as int? ?? 15;
    final timeout = execution['timeout_seconds'] as int? ?? 120;
    final depth = execution['max_delegation_depth'] as int? ?? 0;
    if (iterations < 1 || iterations > 100) {
      throw const FormatException('max_iterations must be 1..100');
    }
    if (timeout < 5 || timeout > 600) {
      throw const FormatException('timeout_seconds must be 5..600');
    }
    if (depth != 0) {
      throw const FormatException('Nested delegation is disabled in schema v1');
    }
    final llmMode = llm['mode'] as String? ?? 'inherit';
    if (llmMode != 'inherit') {
      throw const FormatException(
        'Only inherited LLM profiles are supported in schema v1',
      );
    }
    final memoryMode = memory['mode'] as String? ?? 'hybrid';
    if (!['shared', 'isolated', 'hybrid'].contains(memoryMode)) {
      throw const FormatException('Invalid memory.mode');
    }
    return SubAgentDefinition(
      id: requiredString('id'),
      name: requiredString('name'),
      description: requiredString('description'),
      instructions: requiredString('instructions'),
      llmMode: llmMode,
      llmProfileId: llm['profile_id'] as String?,
      capabilities: strings(json['capabilities']),
      mcpServerIds: strings(json['mcp_servers']),
      memoryMode: memoryMode,
      version: json['version'] as String? ?? '1.0.0',
      requiredConnectorIds: requiredConnectors.toSet().toList(),
      optionalConnectorIds: optionalConnectors.toSet().toList(),
      builtinDependencies: builtinDependencies,
      maxIterations: iterations,
      timeoutSeconds: timeout,
      maxDelegationDepth: depth,
      allowedActions: strings(permissions['allowed_actions']),
      enabled: json['enabled'] as bool? ?? true,
      schemaVersion: version,
      marketplaceManaged: json['marketplace_managed'] as bool? ?? false,
      catalogId: json['catalog_id'] as String?,
      createdAt:
          DateTime.tryParse(json['created_at']?.toString() ?? '')?.toUtc() ??
          DateTime.now().toUtc(),
      updatedAt:
          DateTime.tryParse(json['updated_at']?.toString() ?? '')?.toUtc() ??
          DateTime.now().toUtc(),
    );
  }

  Map<String, dynamic> toJson() => {
    'schema_version': schemaVersion,
    'id': id,
    'name': name,
    'description': description,
    'version': version,
    'instructions': instructions,
    'llm': {'mode': llmMode, 'profile_id': llmProfileId},
    'capabilities': capabilities,
    'mcp_servers': mcpServerIds,
    'memory': {'mode': memoryMode},
    'execution': {
      'max_iterations': maxIterations,
      'timeout_seconds': timeoutSeconds,
      'max_delegation_depth': maxDelegationDepth,
    },
    'permissions': {'allowed_actions': allowedActions},
    'dependencies': {
      'connectors': [
        ...requiredConnectorIds.map((id) => {'id': id, 'required': true}),
        ...optionalConnectorIds.map((id) => {'id': id, 'required': false}),
      ],
      'builtin': builtinDependencies,
    },
    'enabled': enabled,
    'marketplace_managed': marketplaceManaged,
    'catalog_id': catalogId,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };

  String exportJson() => const JsonEncoder.withIndent('  ').convert(toJson());
}
