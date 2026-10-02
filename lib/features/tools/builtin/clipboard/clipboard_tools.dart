import 'package:imrabo/features/tools/builtin/clipboard/clipboard_capability.dart';
import 'package:imrabo/features/tools/config/tool.dart';
import 'package:imrabo/features/tools/config/tool_result.dart';

class ClipboardTools {
  final ClipboardCapability capability;

  const ClipboardTools({required this.capability});

  List<Tool> get tools => [
    ReadClipboardTool(capability: capability),
    WriteClipboardTool(capability: capability),
    ClearClipboardTool(capability: capability),
  ];
}

class ReadClipboardTool implements Tool {
  final ClipboardCapability capability;

  const ReadClipboardTool({required this.capability});

  @override
  String get name => 'read_clipboard';

  @override
  String get description =>
      'Read text currently stored in the device clipboard.';

  @override
  Map<String, dynamic> get inputSchema => {
    'type': 'object',
    'properties': {},
    'additionalProperties': false,
  };

  @override
  Future<ToolResult> execute(Map<String, dynamic> arguments) async {
    try {
      final text = await capability.readText();

      return ToolResult.success({
        'text': text,
        'hasText': text != null && text.isNotEmpty,
      });
    } catch (error) {
      return ToolResult.failure('Failed to read clipboard: $error');
    }
  }
}

class WriteClipboardTool implements Tool {
  final ClipboardCapability capability;

  const WriteClipboardTool({required this.capability});

  @override
  String get name => 'write_clipboard';

  @override
  String get description => 'Write text to the device clipboard.';

  @override
  Map<String, dynamic> get inputSchema => {
    'type': 'object',
    'properties': {
      'text': {
        'type': 'string',
        'description': 'Text to copy to the clipboard.',
      },
    },
    'required': ['text'],
    'additionalProperties': false,
  };

  @override
  Future<ToolResult> execute(Map<String, dynamic> arguments) async {
    final text = arguments['text'];

    if (text is! String) {
      return const ToolResult.failure('text is required and must be a string.');
    }

    try {
      await capability.writeText(text);

      return ToolResult.success({'success': true, 'text': text});
    } catch (error) {
      return ToolResult.failure('Failed to write clipboard: $error');
    }
  }
}

class ClearClipboardTool implements Tool {
  final ClipboardCapability capability;

  const ClearClipboardTool({required this.capability});

  @override
  String get name => 'clear_clipboard';

  @override
  String get description => 'Clear text from the device clipboard.';

  @override
  Map<String, dynamic> get inputSchema => {
    'type': 'object',
    'properties': {},
    'additionalProperties': false,
  };

  @override
  Future<ToolResult> execute(Map<String, dynamic> arguments) async {
    try {
      await capability.clear();

      return const ToolResult.success({'success': true});
    } catch (error) {
      return ToolResult.failure('Failed to clear clipboard: $error');
    }
  }
}
