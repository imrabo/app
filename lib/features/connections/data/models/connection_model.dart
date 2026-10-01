import '../../domain/entities/connection.dart';
import '../../domain/entities/connection_config.dart';
import '../enums/connection_status_enum.dart';
import 'connection_config_model.dart';

class ConnectionModel extends Connection {
  const ConnectionModel({
    required super.id,
    required super.name,
    required super.type,
    required super.status,
    required super.config,
    required super.createdAt,
    super.updatedAt,
    super.metadata,
  });

  factory ConnectionModel.fromJson(Map<String, dynamic> json) {
    return ConnectionModel(
      id: json['id'] as String,
      name: json['name'] as String,
      type: json['type'] as String,
      status: ConnectionStatus.values.byName(json['status'] as String),
      config: ConnectionConfig(
        endpoint: json['config']['endpoint'] as String?,
        parameters: Map<String, dynamic>.from(
          json['config']['parameters'] as Map,
        ),
        metadata: json['config']['metadata'] != null
            ? Map<String, dynamic>.from(json['config']['metadata'] as Map)
            : null,
      ),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
      metadata: json['metadata'] != null
          ? Map<String, dynamic>.from(json['metadata'] as Map)
          : null,
    );
  }

  factory ConnectionModel.fromEntity(Connection entity) {
    return ConnectionModel(
      id: entity.id,
      name: entity.name,
      type: entity.type,
      status: entity.status,
      config: ConnectionConfigModel.fromEntity(entity.config),
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
      metadata: entity.metadata,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'status': status.name,
      'config': (config as ConnectionConfigModel).toJson(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'metadata': metadata,
    };
  }
}
