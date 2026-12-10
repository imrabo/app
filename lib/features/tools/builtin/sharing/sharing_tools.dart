import 'package:imrabo/features/tools/builtin/sharing/sharing_capability.dart';
import 'package:imrabo/features/tools/config/tool.dart';
import 'package:imrabo/features/tools/config/tool_result.dart';

class ShareTextTool implements Tool {
  final SharingCapability capability;
  const ShareTextTool({required this.capability});
  @override
  String get name => 'share_text';
  @override
  String get description => 'Open the native share sheet for text.';
  @override
  Map<String, dynamic> get inputSchema => const {
    'type': 'object',
    'properties': {
      'text': {'type': 'string'},
      'subject': {'type': 'string'},
    },
    'required': ['text'],
  };
  @override
  Future<ToolResult> execute(Map<String, dynamic> a) async {
    final text = a['text'];
    if (text is! String || text.isEmpty) {
      return const ToolResult.failure('text is required.');
    }
    await capability.shareText(text, subject: a['subject'] as String?);
    return const ToolResult.success({'shared': true});
  }
}

class ShareFileTool implements Tool {
  final SharingCapability capability;
  const ShareFileTool({required this.capability});
  @override
  String get name => 'share_file';
  @override
  String get description => 'Open the native share sheet for one file.';
  @override
  Map<String, dynamic> get inputSchema => const {
    'type': 'object',
    'properties': {
      'path': {'type': 'string'},
      'text': {'type': 'string'},
      'subject': {'type': 'string'},
    },
    'required': ['path'],
  };
  @override
  Future<ToolResult> execute(Map<String, dynamic> a) async {
    final path = a['path'];
    if (path is! String || path.isEmpty) {
      return const ToolResult.failure('path is required.');
    }
    await capability.shareFile(
      path,
      text: a['text'] as String?,
      subject: a['subject'] as String?,
    );
    return ToolResult.success({'shared': true, 'path': path});
  }
}

class ShareFilesTool implements Tool {
  final SharingCapability capability;
  const ShareFilesTool({required this.capability});
  @override
  String get name => 'share_files';
  @override
  String get description => 'Open the native share sheet for multiple files.';
  @override
  Map<String, dynamic> get inputSchema => const {
    'type': 'object',
    'properties': {
      'paths': {
        'type': 'array',
        'items': {'type': 'string'},
      },
      'text': {'type': 'string'},
      'subject': {'type': 'string'},
    },
    'required': ['paths'],
  };
  @override
  Future<ToolResult> execute(Map<String, dynamic> a) async {
    final paths = a['paths'];
    if (paths is! List ||
        paths.isEmpty ||
        !paths.every((p) => p is String && p.isNotEmpty)) {
      return const ToolResult.failure(
        'paths must contain at least one file path.',
      );
    }
    await capability.shareFiles(
      paths.cast<String>(),
      text: a['text'] as String?,
      subject: a['subject'] as String?,
    );
    return ToolResult.success({'shared': true, 'count': paths.length});
  }
}

class SharingToolSet {
  final SharingCapability capability;
  const SharingToolSet({required this.capability});
  List<Tool> get tools => [
    ShareTextTool(capability: capability),
    ShareFileTool(capability: capability),
    ShareFilesTool(capability: capability),
  ];
}
