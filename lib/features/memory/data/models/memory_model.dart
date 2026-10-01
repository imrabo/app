import '../../domain/entities/memory.dart';
import '../enums/memory_scope_enum.dart';
import '../enums/memory_type_enum.dart';

class MemoryModel extends Memory {
  const MemoryModel({
    required super.id,
    required super.content,
    required super.type,
    required super.scope,
    required super.createdAt,
    super.updatedAt,
    super.metadata,
  });

  factory MemoryModel.fromJson(Map<String, dynamic> json) {
    return MemoryModel(
      id: json['id'] as String,
      content: json['content'] as String,
      type: MemoryType.values.byName(
        json['type'] as String,
      ),
      scope: MemoryScope.values.byName(
        json['scope'] as String,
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

  factory MemoryModel.fromEntity(Memory entity) {
    return MemoryModel(
      id: entity.id,
      content: entity.content,
      type: entity.type,
      scope: entity.scope,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
      metadata: entity.metadata,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'type': type.name,
      'scope': scope.name,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'metadata': metadata,
    };
  }
}