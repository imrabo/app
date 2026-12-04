import '../../data/enums/memory_scope_enum.dart';
import '../../data/enums/memory_type_enum.dart';

class Memory {
  final String id;
  final String content;
  final MemoryType type;
  final MemoryScope scope;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final Map<String, dynamic>? metadata;

  const Memory({
    required this.id,
    required this.content,
    required this.type,
    required this.scope,
    required this.createdAt,
    this.updatedAt,
    this.metadata,
  });
}
