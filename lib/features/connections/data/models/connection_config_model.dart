import '../../domain/entities/connection_config.dart';

class ConnectionConfigModel {
  final String? endpoint;
  final Map<String, dynamic> parameters;
  final Map<String, dynamic>? metadata;
  const ConnectionConfigModel({
    required this.endpoint,
    required this.parameters,
    this.metadata,
  });

  factory ConnectionConfigModel.fromJson(Map<String, dynamic> json) {
    return ConnectionConfigModel(
      endpoint: json['endpoint'] as String?,
      parameters: json['parameters'] != null
          ? Map<String, dynamic>.from(json['parameters'] as Map)
          : const {},
      metadata: json['metadata'] != null
          ? Map<String, dynamic>.from(json['metadata'] as Map)
          : null,
    );
  }

  factory ConnectionConfigModel.fromEntity(ConnectionConfig entity) {
    return ConnectionConfigModel(
      endpoint: entity.endpoint,
      parameters: entity.parameters,
      metadata: entity.metadata,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'endpoint': endpoint,
      'parameters': parameters,
      'metadata': metadata,
    };
  }
}
