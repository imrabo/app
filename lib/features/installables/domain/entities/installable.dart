import 'package:imrabo/features/installables/domain/entities/installable_manifest.dart';

import '../../data/enums/installable_source_enum.dart';
import '../../data/enums/installable_status_enum.dart';
import '../../data/enums/installable_type_enum.dart';

class Installable {
  final String id;
  final String name;
  final String version;
  final String description;
  final InstallableType type;
  final InstallableStatus status;
  final InstallableSource source;
  final InstallableManifest manifest;
  final DateTime installedAt;
  final DateTime? updatedAt;
  final Map<String, dynamic>? metadata;

  const Installable({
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
}