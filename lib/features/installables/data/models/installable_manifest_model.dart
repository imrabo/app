import '../../domain/entities/installable_manifest.dart';

class InstallableManifestModel extends InstallableManifest {
  const InstallableManifestModel({
    required super.id,
    required super.name,
    required super.version,
    required super.description,
    super.capabilities,
    super.permissions,
    super.configuration,
    super.metadata,
  });

  factory InstallableManifestModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return InstallableManifestModel(
      id: json['id'] as String,
      name: json['name'] as String,
      version: json['version'] as String,
      description: json['description'] as String,
      capabilities: json['capabilities'] != null
          ? List<String>.from(json['capabilities'] as List)
          : const [],
      permissions: json['permissions'] != null
          ? List<String>.from(json['permissions'] as List)
          : const [],
      configuration: json['configuration'] != null
          ? Map<String, dynamic>.from(
              json['configuration'] as Map,
            )
          : null,
      metadata: json['metadata'] != null
          ? Map<String, dynamic>.from(json['metadata'] as Map)
          : null,
    );
  }

  factory InstallableManifestModel.fromEntity(
    InstallableManifest entity,
  ) {
    return InstallableManifestModel(
      id: entity.id,
      name: entity.name,
      version: entity.version,
      description: entity.description,
      capabilities: entity.capabilities,
      permissions: entity.permissions,
      configuration: entity.configuration,
      metadata: entity.metadata,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'version': version,
      'description': description,
      'capabilities': capabilities,
      'permissions': permissions,
      'configuration': configuration,
      'metadata': metadata,
    };
  }
}