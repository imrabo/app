import 'package:imrabo/features/tools/builtin/audio/audio_capability.dart';
import 'package:imrabo/features/tools/config/tool.dart';
import 'package:imrabo/features/tools/config/tool_result.dart';

class PlayAudioTool implements Tool {
  final AudioCapability capability;
  const PlayAudioTool({required this.capability});
  @override
  String get name => 'audio_play';
  @override
  String get description => 'Play an audio file from a local device path.';
  @override
  Map<String, dynamic> get inputSchema => const {
    'type': 'object',
    'properties': {
      'source': {'type': 'string', 'description': 'Local audio file path.'},
    },
    'required': ['source'],
  };
  @override
  Future<ToolResult> execute(Map<String, dynamic> arguments) async {
    final source = arguments['source'];
    if (source is! String || source.trim().isEmpty) {
      return const ToolResult.failure('source is required.');
    }
    await capability.playAudio(source);
    return ToolResult.success({'playing': true, 'source': source});
  }
}

class PauseAudioTool implements Tool {
  final AudioCapability capability;
  const PauseAudioTool({required this.capability});
  @override
  String get name => 'audio_pause';
  @override
  String get description => 'Pause the currently playing audio.';
  @override
  Map<String, dynamic> get inputSchema => const {
    'type': 'object',
    'properties': {},
  };
  @override
  Future<ToolResult> execute(Map<String, dynamic> arguments) async {
    await capability.pauseAudio();
    return const ToolResult.success({'paused': true});
  }
}

class ResumeAudioTool implements Tool {
  final AudioCapability capability;
  const ResumeAudioTool({required this.capability});
  @override
  String get name => 'audio_resume';
  @override
  String get description => 'Resume paused audio.';
  @override
  Map<String, dynamic> get inputSchema => const {
    'type': 'object',
    'properties': {},
  };
  @override
  Future<ToolResult> execute(Map<String, dynamic> arguments) async {
    await capability.resumeAudio();
    return const ToolResult.success({'resumed': true});
  }
}

class StopAudioTool implements Tool {
  final AudioCapability capability;
  const StopAudioTool({required this.capability});
  @override
  String get name => 'audio_stop';
  @override
  String get description => 'Stop audio playback.';
  @override
  Map<String, dynamic> get inputSchema => const {
    'type': 'object',
    'properties': {},
  };
  @override
  Future<ToolResult> execute(Map<String, dynamic> arguments) async {
    await capability.stopAudio();
    return const ToolResult.success({'stopped': true});
  }
}

class SetAudioVolumeTool implements Tool {
  final AudioCapability capability;
  const SetAudioVolumeTool({required this.capability});
  @override
  String get name => 'audio_set_volume';
  @override
  String get description => 'Set audio playback volume from 0.0 to 1.0.';
  @override
  Map<String, dynamic> get inputSchema => const {
    'type': 'object',
    'properties': {
      'volume': {'type': 'number', 'minimum': 0, 'maximum': 1},
    },
    'required': ['volume'],
  };
  @override
  Future<ToolResult> execute(Map<String, dynamic> arguments) async {
    final value = arguments['volume'];
    if (value is! num) {
      return const ToolResult.failure('volume must be a number.');
    }
    final volume = value.toDouble();
    if (volume < 0 || volume > 1) {
      return const ToolResult.failure('volume must be between 0 and 1.');
    }
    await capability.setVolume(volume);
    return ToolResult.success({'volume': volume});
  }
}

class SpeakTextTool implements Tool {
  final AudioCapability capability;
  const SpeakTextTool({required this.capability});
  @override
  String get name => 'audio_speak';
  @override
  String get description =>
      'Speak text using the device text-to-speech engine.';
  @override
  Map<String, dynamic> get inputSchema => const {
    'type': 'object',
    'properties': {
      'text': {'type': 'string'},
      'language': {'type': 'string'},
      'rate': {'type': 'number'},
      'pitch': {'type': 'number'},
      'volume': {'type': 'number', 'minimum': 0, 'maximum': 1},
    },
    'required': ['text'],
  };
  @override
  Future<ToolResult> execute(Map<String, dynamic> arguments) async {
    final text = arguments['text'];
    if (text is! String || text.trim().isEmpty) {
      return const ToolResult.failure('text is required.');
    }
    await capability.speakText(
      text,
      language: arguments['language'] as String?,
      rate: (arguments['rate'] as num?)?.toDouble(),
      pitch: (arguments['pitch'] as num?)?.toDouble(),
      volume: (arguments['volume'] as num?)?.toDouble(),
    );
    return const ToolResult.success({'spoken': true});
  }
}

class AudioToolSet {
  final AudioCapability capability;
  const AudioToolSet({required this.capability});
  List<Tool> get tools => [
    PlayAudioTool(capability: capability),
    PauseAudioTool(capability: capability),
    ResumeAudioTool(capability: capability),
    StopAudioTool(capability: capability),
    SetAudioVolumeTool(capability: capability),
    SpeakTextTool(capability: capability),
  ];
}
