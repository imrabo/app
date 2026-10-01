import '../../domain/entities/installable.dart';
import '../../domain/entities/installable_manifest.dart';
import '../enums/installable_source_enum.dart';
import '../enums/installable_status_enum.dart';
import '../enums/installable_type_enum.dart';
import 'installable_manifest_model.dart';

class InstallableModel {
  final String id;
  final String name;
  final String version;
  final String description;
  final InstallableType type;
  final InstallableStatus status;
  final InstallableSource source;
  final InstallableManifestModel manifest;
  final DateTime installedAt;
  final DateTime? updatedAt;
  final Map<String, dynamic>? metadata;

  const InstallableModel({
    required this.id,
    required this.name,
    required this.version,
    required this.description,
    required this.type,
    required this.status,
    required this.source,
    required this.manifest,
    required this.installedAt,
    this.updatedAt,
    this.metadata,
  });

  factory InstallableModel.fromJson(Map<String, dynamic> json) {
    return InstallableModel(
      id: json['id'] as String,
      name: json['name'] as String,
      version: json['version'] as String,
      description: json['description'] as String,
      type: InstallableType.values.byName(json['type'] as String),
      status: InstallableStatus.values.byName(json['status'] as String),
      source: InstallableSource.values.byName(json['source'] as String),
      manifest: InstallableManifestModel.fromJson(
        Map<String, dynamic>.from(json['manifest'] as Map),
      ),
      installedAt: DateTime.parse(json['installedAt'] as String),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
      metadata: json['metadata'] != null
          ? Map<String, dynamic>.from(json['metadata'] as Map)
          : null,
    );
  }

  factory InstallableModel.fromEntity(Installable entity) {
    return InstallableModel(
      id: entity.id,
      name: entity.name,
      version: entity.version,
      description: entity.description,
      type: entity.type,
      status: entity.status,
      source: entity.source,
      manifest: InstallableManifestModel.fromEntity(entity.manifest),
      installedAt: entity.installedAt,
      updatedAt: entity.updatedAt,
      metadata: entity.metadata,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'version': version,
      'description': description,
      'type': type.name,
      'status': status.name,
      'source': source.name,
      'manifest': (manifest as InstallableManifestModel).toJson(),
      'installedAt': installedAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'metadata': metadata,
    };
  }
}
