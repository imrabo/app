import 'package:imrabo/features/tools/builtin/calculator/calculator_capability.dart';
import 'package:imrabo/features/tools/config/tool.dart';
import 'package:imrabo/features/tools/config/tool_result.dart';

class CalculatorTool implements Tool {
  final CalculatorCapability capability;

  const CalculatorTool({required this.capability});

  @override
  String get name => 'calculator';

  @override
  String get description => 'Evaluate a mathematical expression.';

  @override
  Map<String, dynamic> get inputSchema => {
    'type': 'object',
    'properties': {
      'expression': {
        'type': 'string',
        'description': 'Mathematical expression to evaluate.',
      },
    },
    'required': ['expression'],
  };

  @override
  Future<ToolResult> execute(Map<String, dynamic> arguments) async {
    final expression = arguments['expression'];

    if (expression is! String || expression.trim().isEmpty) {
      return const ToolResult.failure('expression is required.');
    }

    final result = capability.calculate(expression);

    return ToolResult.success({'result': result});
  }
}
