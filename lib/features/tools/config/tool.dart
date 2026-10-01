import 'package:imrabo/features/tools/config/tool_result.dart';

abstract interface class Tool {
  String get name;

  String get description;

  Map<String, dynamic> get inputSchema;

  Future<ToolResult> execute(Map<String, dynamic> arguments);
}
