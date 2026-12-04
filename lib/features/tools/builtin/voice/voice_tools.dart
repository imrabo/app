import 'package:imrabo/features/tools/builtin/voice/voice_capability.dart';
import 'package:imrabo/features/tools/config/tool.dart';
import 'package:imrabo/features/tools/config/tool_result.dart';

class VoiceListenTool implements Tool {
  final VoiceCapability capability;
  const VoiceListenTool({required this.capability});
  @override
  String get name => 'voice_listen';
  @override
  String get description =>
      'Listen through the microphone until speech recognition produces a final result.';
  @override
  Map<String, dynamic> get inputSchema => const {
    'type': 'object',
    'properties': {
      'locale': {'type': 'string'},
      'listenForSeconds': {'type': 'integer', 'minimum': 1, 'maximum': 60},
      'pauseForSeconds': {'type': 'integer', 'minimum': 1, 'maximum': 10},
    },
  };
  @override
  Future<ToolResult> execute(Map<String, dynamic> a) async {
    final locale = a['locale'] as String?;
    final listenSeconds = (a['listenForSeconds'] as num?)?.toInt() ?? 30;
    final pauseSeconds = (a['pauseForSeconds'] as num?)?.toInt() ?? 3;
    if (listenSeconds < 1 ||
        listenSeconds > 60 ||
        pauseSeconds < 1 ||
        pauseSeconds > 10) {
      return const ToolResult.failure(
        'listenForSeconds must be 1-60 and pauseForSeconds must be 1-10.',
      );
    }
    final result = await capability.listen(
      locale: locale,
      listenFor: Duration(seconds: listenSeconds),
      pauseFor: Duration(seconds: pauseSeconds),
    );
    return ToolResult.success(result);
  }
}

class VoiceLocalesTool implements Tool {
  final VoiceCapability capability;
  const VoiceLocalesTool({required this.capability});
  @override
  String get name => 'voice_locales';
  @override
  String get description =>
      'List speech-recognition locales available on the device.';
  @override
  Map<String, dynamic> get inputSchema => const {
    'type': 'object',
    'properties': {},
  };
  @override
  Future<ToolResult> execute(Map<String, dynamic> a) async {
    return ToolResult.success({'locales': await capability.locales()});
  }
}

class VoiceToolSet {
  final VoiceCapability capability;
  const VoiceToolSet({required this.capability});
  List<Tool> get tools => [
    VoiceListenTool(capability: capability),
    VoiceLocalesTool(capability: capability),
  ];
}
