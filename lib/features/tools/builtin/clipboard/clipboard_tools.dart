import 'package:imrabo/features/tools/builtin/clipboard/clipboard_capability.dart';
import 'package:imrabo/features/tools/config/tool.dart';
import 'package:imrabo/features/tools/config/tool_result.dart';

class ReadClipboardTool implements Tool {
  final ClipboardCapability capability;
  const ReadClipboardTool({required this.capability});
  @override
  String get name => 'clipboard_read';
  @override
  String get description => 'Read text from the system clipboard.';
  @override
  Map<String, dynamic> get inputSchema => const {
    'type': 'object',
    'properties': {},
  };
  @override
  Future<ToolResult> execute(Map<String, dynamic> arguments) async {
    final text = await capability.readText();
    return ToolResult.success({
      'text': text,
      'hasText': text?.isNotEmpty == true,
    });
  }
}

class WriteClipboardTool implements Tool {
  final ClipboardCapability capability;
  const WriteClipboardTool({required this.capability});
  @override
  String get name => 'clipboard_write';
  @override
  String get description => 'Write text to the system clipboard.';
  @override
  Map<String, dynamic> get inputSchema => const {
    'type': 'object',
    'properties': {
      'text': {'type': 'string'},
    },
    'required': ['text'],
  };
  @override
  Future<ToolResult> execute(Map<String, dynamic> arguments) async {
    final text = arguments['text'];
    if (text is! String) return const ToolResult.failure('text is required.');
    await capability.writeText(text);
    return ToolResult.success({'written': true, 'text': text});
  }
}

class ClearClipboardTool implements Tool {
  final ClipboardCapability capability;
  const ClearClipboardTool({required this.capability});
  @override
  String get name => 'clipboard_clear';
  @override
  String get description => 'Clear text from the system clipboard.';
  @override
  Map<String, dynamic> get inputSchema => const {
    'type': 'object',
    'properties': {},
  };
  @override
  Future<ToolResult> execute(Map<String, dynamic> arguments) async {
    await capability.clear();
    return const ToolResult.success({'cleared': true});
  }
}

class ClipboardToolSet {
  final ClipboardCapability capability;
  const ClipboardToolSet({required this.capability});
  List<Tool> get tools => [
    ReadClipboardTool(capability: capability),
    WriteClipboardTool(capability: capability),
    ClearClipboardTool(capability: capability),
  ];
}
