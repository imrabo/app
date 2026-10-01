import 'package:imrabo/features/tools/config/tool_registry.dart';
import 'package:imrabo/features/tools/config/tool_result.dart';

class ToolExecutor {
  final ToolRegistry registry;

  const ToolExecutor({required this.registry});

  Future<ToolResult> execute(
    String name,
    Map<String, dynamic> arguments,
  ) async {
    final tool = registry.get(name);

    if (tool == null) {
      return ToolResult.failure('Unknown tool: $name');
    }

    try {
      return await tool.execute(arguments);
    } catch (error) {
      return ToolResult.failure('Tool execution failed: $error');
    }
  }
}
