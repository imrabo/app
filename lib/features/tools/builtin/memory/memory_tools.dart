import 'package:imrabo/features/memory/data/enums/memory_scope_enum.dart';
import 'package:imrabo/features/memory/data/enums/memory_type_enum.dart';
import 'package:imrabo/features/memory/domain/entities/memory.dart';
import 'package:imrabo/features/tools/builtin/memory/memory_capability.dart';
import 'package:imrabo/features/tools/config/tool.dart';
import 'package:imrabo/features/tools/config/tool_result.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

Map<String, dynamic> _memoryJson(Memory m) => {
  'id': m.id,
  'content': m.content,
  'type': m.type.name,
  'scope': m.scope.name,
  'createdAt': m.createdAt.toIso8601String(),
  'updatedAt': m.updatedAt?.toIso8601String(),
  'metadata': m.metadata,
};

class MemorySearchTool implements Tool {
  final MemoryCapability capability;
  const MemorySearchTool({required this.capability});
  @override
  String get name => 'memory_search';
  @override
  String get description => 'Search stored memories by text.';
  @override
  Map<String, dynamic> get inputSchema => const {
    'type': 'object',
    'properties': {
      'query': {'type': 'string'},
    },
    'required': ['query'],
  };
  @override
  Future<ToolResult> execute(Map<String, dynamic> a) async {
    final query = a['query'];
    if (query is! String || query.trim().isEmpty) {
      return const ToolResult.failure('query is required.');
    }
    final memories = await capability.search(query.trim());
    return ToolResult.success({'memories': memories.map(_memoryJson).toList()});
  }
}

class MemoryListTool implements Tool {
  final MemoryCapability capability;
  const MemoryListTool({required this.capability});
  @override
  String get name => 'memory_list';
  @override
  String get description => 'List stored memories.';
  @override
  Map<String, dynamic> get inputSchema => const {
    'type': 'object',
    'properties': {},
  };
  @override
  Future<ToolResult> execute(Map<String, dynamic> a) async {
    final memories = await capability.list();
    return ToolResult.success({'memories': memories.map(_memoryJson).toList()});
  }
}

class MemoryGetTool implements Tool {
  final MemoryCapability capability;
  const MemoryGetTool({required this.capability});
  @override
  String get name => 'memory_get';
  @override
  String get description => 'Get one stored memory by ID.';
  @override
  Map<String, dynamic> get inputSchema => const {
    'type': 'object',
    'properties': {
      'id': {'type': 'string'},
    },
    'required': ['id'],
  };
  @override
  Future<ToolResult> execute(Map<String, dynamic> a) async {
    final id = a['id'];
    if (id is! String || id.trim().isEmpty) {
      return const ToolResult.failure('id is required.');
    }
    final memory = await capability.get(id);
    return memory == null
        ? ToolResult.failure('Memory not found: $id')
        : ToolResult.success(_memoryJson(memory));
  }
}

class MemoryCreateTool implements Tool {
  final MemoryCapability capability;
  const MemoryCreateTool({required this.capability});
  @override
  String get name => 'memory_create';
  @override
  String get description => 'Create a persistent memory for future agent use.';
  @override
  Map<String, dynamic> get inputSchema => const {
    'type': 'object',
    'properties': {
      'content': {'type': 'string'},
      'type': {
        'type': 'string',
        'enum': [
          'fact',
          'preference',
          'instruction',
          'context',
          'conversation',
        ],
      },
      'scope': {
        'type': 'string',
        'enum': ['global', 'conversation', 'workspace'],
      },
    },
    'required': ['content', 'type', 'scope'],
  };
  @override
  Future<ToolResult> execute(Map<String, dynamic> a) async {
    final content = a['content'];
    final type = a['type'];
    final scope = a['scope'];
    if (content is! String ||
        content.trim().isEmpty ||
        type is! String ||
        scope is! String) {
      return const ToolResult.failure('content, type, and scope are required.');
    }
    final memory = Memory(
      id: _uuid.v4(),
      content: content.trim(),
      type: MemoryType.values.byName(type),
      scope: MemoryScope.values.byName(scope),
      createdAt: DateTime.now(),
    );
    await capability.create(memory);
    return ToolResult.success(_memoryJson(memory));
  }
}

class MemoryUpdateTool implements Tool {
  final MemoryCapability capability;
  const MemoryUpdateTool({required this.capability});
  @override
  String get name => 'memory_update';
  @override
  String get description =>
      'Update the content or metadata of an existing memory.';
  @override
  Map<String, dynamic> get inputSchema => const {
    'type': 'object',
    'properties': {
      'id': {'type': 'string'},
      'content': {'type': 'string'},
      'type': {
        'type': 'string',
        'enum': [
          'fact',
          'preference',
          'instruction',
          'context',
          'conversation',
        ],
      },
      'scope': {
        'type': 'string',
        'enum': ['global', 'conversation', 'workspace'],
      },
    },
    'required': ['id', 'content', 'type', 'scope'],
  };
  @override
  Future<ToolResult> execute(Map<String, dynamic> a) async {
    final id = a['id'];
    final content = a['content'];
    final type = a['type'];
    final scope = a['scope'];
    if (id is! String ||
        id.trim().isEmpty ||
        content is! String ||
        content.trim().isEmpty ||
        type is! String ||
        type.trim().isEmpty ||
        scope is! String ||
        scope.trim().isEmpty) {
      return const ToolResult.failure(
        'id, content, type, and scope are required.',
      );
    }
    final existing = await capability.get(id);
    if (existing == null) return ToolResult.failure('Memory not found: $id');
    final memory = Memory(
      id: existing.id,
      content: content.trim(),
      type: MemoryType.values.byName(type),
      scope: MemoryScope.values.byName(scope),
      createdAt: existing.createdAt,
      updatedAt: DateTime.now(),
      metadata: existing.metadata,
    );
    await capability.update(memory);
    return ToolResult.success(_memoryJson(memory));
  }
}

class MemoryDeleteTool implements Tool {
  final MemoryCapability capability;
  const MemoryDeleteTool({required this.capability});
  @override
  String get name => 'memory_delete';
  @override
  String get description => 'Delete a stored memory by ID.';
  @override
  Map<String, dynamic> get inputSchema => const {
    'type': 'object',
    'properties': {
      'id': {'type': 'string'},
    },
    'required': ['id'],
  };
  @override
  Future<ToolResult> execute(Map<String, dynamic> a) async {
    final id = a['id'];
    if (id is! String || id.trim().isEmpty) {
      return const ToolResult.failure('id is required.');
    }
    await capability.delete(id);
    return ToolResult.success({'deleted': true, 'id': id});
  }
}

class MemoryToolSet {
  final MemoryCapability capability;
  const MemoryToolSet({required this.capability});
  List<Tool> get tools => [
    MemorySearchTool(capability: capability),
    MemoryListTool(capability: capability),
    MemoryGetTool(capability: capability),
    MemoryCreateTool(capability: capability),
    MemoryUpdateTool(capability: capability),
    MemoryDeleteTool(capability: capability),
  ];
}
