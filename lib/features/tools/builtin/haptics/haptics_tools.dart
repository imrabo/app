import 'package:imrabo/features/tools/builtin/haptics/haptics_capability.dart';
import 'package:imrabo/features/tools/config/tool.dart';
import 'package:imrabo/features/tools/config/tool_result.dart';

class HapticTool implements Tool {
  final HapticsCapability capability;
  const HapticTool({required this.capability});
  String get name => 'haptics_feedback';
  String get description => 'Trigger a device haptic feedback pattern.';
  Map<String, dynamic> get inputSchema => const {
    'type': 'object',
    'properties': {
      'type': {'type': 'string', 'enum': ['light', 'medium', 'heavy', 'selection', 'success', 'warning', 'error']},
    },
    'required': ['type'],
  };
  Future<ToolResult> execute(Map<String, dynamic> a) async {
    final type = a['type'];
    if (type is! String) return const ToolResult.failure('type is required.');
    switch (type) {
      case 'light': await capability.light();
      case 'medium': await capability.medium();
      case 'heavy': await capability.heavy();
      case 'selection': await capability.selection();
      case 'success': await capability.success();
      case 'warning': await capability.warning();
      case 'error': await capability.error();
      default: return ToolResult.failure('Unknown haptic type: $type');
    }
    return ToolResult.success({'triggered': true, 'type': type});
  }
}

class HapticsToolSet {
  final HapticsCapability capability;
  const HapticsToolSet({required this.capability});
  List<Tool> get tools => [HapticTool(capability: capability)];
}
