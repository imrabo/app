import 'dart:convert';
import 'package:imrabo/features/tools/builtin/files/file_capability.dart';
import 'package:imrabo/features/tools/config/tool.dart';
import 'package:imrabo/features/tools/config/tool_result.dart';

String? _stringArg(Map<String, dynamic> a, String key) =>
    a[key] is String ? (a[key] as String).trim() : null;

List<String>? _stringListArg(Map<String, dynamic> a, String key) {
  final value = a[key];
  if (value is! List) return null;
  return value.whereType<String>().toList(growable: false);
}

class FileExistsTool implements Tool {
  final FilesCapability capability;
  const FileExistsTool({required this.capability});
  String get name => 'file_exists';
  String get description => 'Check whether a filesystem path exists.';
  Map<String, dynamic> get inputSchema => const {
    'type': 'object', 'properties': {'path': {'type': 'string'}}, 'required': ['path'],
  };
  Future<ToolResult> execute(Map<String, dynamic> a) async {
    final path = _stringArg(a, 'path');
    if (path == null || path.isEmpty) return const ToolResult.failure('path is required.');
    return ToolResult.success({'path': path, 'exists': await capability.exists(path)});
  }
}

class ReadTextFileTool implements Tool {
  final FilesCapability capability;
  const ReadTextFileTool({required this.capability});
  String get name => 'file_read_text';
  String get description => 'Read a UTF-8 text file.';
  Map<String, dynamic> get inputSchema => const {
    'type': 'object', 'properties': {'path': {'type': 'string'}}, 'required': ['path'],
  };
  Future<ToolResult> execute(Map<String, dynamic> a) async {
    final path = _stringArg(a, 'path');
    if (path == null || path.isEmpty) return const ToolResult.failure('path is required.');
    final text = await capability.readText(path);
    if (text == null) return ToolResult.failure('File not found: $path');
    return ToolResult.success({'path': path, 'content': text});
  }
}

class WriteTextFileTool implements Tool {
  final FilesCapability capability;
  const WriteTextFileTool({required this.capability});
  String get name => 'file_write_text';
  String get description => 'Write UTF-8 text to a file, creating parent directories as needed.';
  Map<String, dynamic> get inputSchema => const {
    'type': 'object',
    'properties': {'path': {'type': 'string'}, 'content': {'type': 'string'}},
    'required': ['path', 'content'],
  };
  Future<ToolResult> execute(Map<String, dynamic> a) async {
    final path = _stringArg(a, 'path');
    final content = a['content'];
    if (path == null || path.isEmpty || content is! String) {
      return const ToolResult.failure('path and content are required.');
    }
    await capability.writeText(path, content);
    return ToolResult.success({'written': true, 'path': path, 'bytes': utf8.encode(content).length});
  }
}

class DeleteFileTool implements Tool {
  final FilesCapability capability;
  const DeleteFileTool({required this.capability});
  String get name => 'file_delete';
  String get description => 'Delete a file at a filesystem path.';
  Map<String, dynamic> get inputSchema => const {
    'type': 'object', 'properties': {'path': {'type': 'string'}}, 'required': ['path'],
  };
  Future<ToolResult> execute(Map<String, dynamic> a) async {
    final path = _stringArg(a, 'path');
    if (path == null || path.isEmpty) return const ToolResult.failure('path is required.');
    await capability.delete(path);
    return ToolResult.success({'deleted': true, 'path': path});
  }
}

class ListDirectoryTool implements Tool {
  final FilesCapability capability;
  const ListDirectoryTool({required this.capability});
  String get name => 'file_list_directory';
  String get description => 'List entries in a directory.';
  Map<String, dynamic> get inputSchema => const {
    'type': 'object', 'properties': {'path': {'type': 'string'}}, 'required': ['path'],
  };
  Future<ToolResult> execute(Map<String, dynamic> a) async {
    final path = _stringArg(a, 'path');
    if (path == null || path.isEmpty) return const ToolResult.failure('path is required.');
    return ToolResult.success({'path': path, 'entries': await capability.listDirectory(path)});
  }
}

class SearchFilesTool implements Tool {
  final FilesCapability capability;
  const SearchFilesTool({required this.capability});
  String get name => 'file_search';
  String get description => 'Recursively search file and directory names under a path.';
  Map<String, dynamic> get inputSchema => const {
    'type': 'object',
    'properties': {'path': {'type': 'string'}, 'query': {'type': 'string'}},
    'required': ['path', 'query'],
  };
  Future<ToolResult> execute(Map<String, dynamic> a) async {
    final path = _stringArg(a, 'path');
    final query = _stringArg(a, 'query');
    if (path == null || query == null || path.isEmpty || query.isEmpty) {
      return const ToolResult.failure('path and query are required.');
    }
    return ToolResult.success({'matches': await capability.searchFiles(path, query)});
  }
}

class CopyFileTool implements Tool {
  final FilesCapability capability;
  const CopyFileTool({required this.capability});
  String get name => 'file_copy';
  String get description => 'Copy a file to another path.';
  Map<String, dynamic> get inputSchema => const {
    'type': 'object',
    'properties': {'source': {'type': 'string'}, 'destination': {'type': 'string'}},
    'required': ['source', 'destination'],
  };
  Future<ToolResult> execute(Map<String, dynamic> a) async {
    final source = _stringArg(a, 'source');
    final destination = _stringArg(a, 'destination');
    if (source == null || destination == null || source.isEmpty || destination.isEmpty) {
      return const ToolResult.failure('source and destination are required.');
    }
    await capability.copy(source, destination);
    return ToolResult.success({'copied': true, 'source': source, 'destination': destination});
  }
}

class MoveFileTool implements Tool {
  final FilesCapability capability;
  const MoveFileTool({required this.capability});
  String get name => 'file_move';
  String get description => 'Move a file to another path.';
  Map<String, dynamic> get inputSchema => const {
    'type': 'object',
    'properties': {'source': {'type': 'string'}, 'destination': {'type': 'string'}},
    'required': ['source', 'destination'],
  };
  Future<ToolResult> execute(Map<String, dynamic> a) async {
    final source = _stringArg(a, 'source');
    final destination = _stringArg(a, 'destination');
    if (source == null || destination == null || source.isEmpty || destination.isEmpty) {
      return const ToolResult.failure('source and destination are required.');
    }
    await capability.move(source, destination);
    return ToolResult.success({'moved': true, 'source': source, 'destination': destination});
  }
}

class RenameFileTool implements Tool {
  final FilesCapability capability;
  const RenameFileTool({required this.capability});
  String get name => 'file_rename';
  String get description => 'Rename a file within its current directory.';
  Map<String, dynamic> get inputSchema => const {
    'type': 'object',
    'properties': {'path': {'type': 'string'}, 'newName': {'type': 'string'}},
    'required': ['path', 'newName'],
  };
  Future<ToolResult> execute(Map<String, dynamic> a) async {
    final path = _stringArg(a, 'path');
    final newName = _stringArg(a, 'newName');
    if (path == null || newName == null || path.isEmpty || newName.isEmpty) {
      return const ToolResult.failure('path and newName are required.');
    }
    await capability.rename(path, newName);
    return ToolResult.success({'renamed': true, 'path': path, 'newName': newName});
  }
}

class PickFileTool implements Tool {
  final FilesCapability capability;
  const PickFileTool({required this.capability});
  String get name => 'file_pick';
  String get description => 'Open the native file picker and return the selected path.';
  Map<String, dynamic> get inputSchema => const {
    'type': 'object',
    'properties': {'allowedExtensions': {'type': 'array', 'items': {'type': 'string'}}},
  };
  Future<ToolResult> execute(Map<String, dynamic> a) async {
    final path = await capability.pickFile(
      allowedExtensions: _stringListArg(a, 'allowedExtensions'),
    );
    return ToolResult.success({'path': path});
  }
}

class SaveFileTool implements Tool {
  final FilesCapability capability;
  const SaveFileTool({required this.capability});
  String get name => 'file_save_dialog';
  String get description => 'Open the native save-file dialog and return the selected destination.';
  Map<String, dynamic> get inputSchema => const {
    'type': 'object',
    'properties': {
      'suggestedName': {'type': 'string'},
      'allowedExtensions': {'type': 'array', 'items': {'type': 'string'}},
    },
  };
  Future<ToolResult> execute(Map<String, dynamic> a) async {
    final path = await capability.saveFile(
      suggestedName: _stringArg(a, 'suggestedName'),
      allowedExtensions: _stringListArg(a, 'allowedExtensions'),
    );
    return ToolResult.success({'path': path});
  }
}

class FileToolSet {
  final FilesCapability capability;
  const FileToolSet({required this.capability});
  List<Tool> get tools => [
    FileExistsTool(capability: capability),
    ReadTextFileTool(capability: capability),
    WriteTextFileTool(capability: capability),
    DeleteFileTool(capability: capability),
    ListDirectoryTool(capability: capability),
    SearchFilesTool(capability: capability),
    CopyFileTool(capability: capability),
    MoveFileTool(capability: capability),
    RenameFileTool(capability: capability),
    PickFileTool(capability: capability),
    SaveFileTool(capability: capability),
  ];
}
