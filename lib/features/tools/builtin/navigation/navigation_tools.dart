import 'package:imrabo/features/tools/builtin/navigation/navigation_capability.dart';
import 'package:imrabo/features/tools/config/tool.dart';
import 'package:imrabo/features/tools/config/tool_result.dart';

class OpenUrlTool implements Tool {
  final NavigationCapability capability;
  const OpenUrlTool({required this.capability});
  @override
  String get name => 'navigation_open_url';
  @override
  String get description =>
      'Open a URL using the device browser or supported application.';
  @override
  Map<String, dynamic> get inputSchema => const {
    'type': 'object',
    'properties': {
      'url': {'type': 'string'},
      'external': {'type': 'boolean', 'default': true},
    },
    'required': ['url'],
  };
  @override
  Future<ToolResult> execute(Map<String, dynamic> a) async {
    final raw = a['url'];
    if (raw is! String || raw.trim().isEmpty) {
      return const ToolResult.failure('url is required.');
    }
    final uri = Uri.tryParse(raw.trim());
    if (uri == null || !uri.hasScheme) {
      return const ToolResult.failure('url must be a valid absolute URI.');
    }
    if (!await capability.canOpen(uri)) {
      return ToolResult.failure('Cannot open URL: $raw');
    }
    final opened = await capability.openUrl(
      uri,
      external: a['external'] != false,
    );
    return ToolResult.success({'opened': opened, 'url': raw});
  }
}

class NavigationToolSet {
  final NavigationCapability capability;
  const NavigationToolSet({required this.capability});
  List<Tool> get tools => [OpenUrlTool(capability: capability)];
}
