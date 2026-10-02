import 'package:imrabo/features/tools/config/tool.dart';

class ToolRegistry {
  final Map<String, Tool> _tools = {};

  void register(Tool tool) {
    if (_tools.containsKey(tool.name)) {
      throw StateError('Tool already registered: ${tool.name}');
    }

    _tools[tool.name] = tool;
  }

  void unregister(String name) {
    _tools.remove(name);
  }

  Tool? get(String name) {
    return _tools[name];
  }

  bool contains(String name) {
    return _tools.containsKey(name);
  }

  List<Tool> get all => List.unmodifiable(_tools.values);

  int get length => _tools.length;

  bool get isEmpty => _tools.isEmpty;

  bool get isNotEmpty => _tools.isNotEmpty;

  List<Map<String, dynamic>> get definitions {
    return _tools.values
        .map(
          (tool) => {
            'type': 'function',
            'function': {
              'name': tool.name,
              'description': tool.description,
              'parameters': tool.inputSchema,
            },
          },
        )
        .toList();
  }
}
