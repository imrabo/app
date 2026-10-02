import 'package:imrabo/features/tools/builtin/permissions/permission_capability.dart';
import 'package:imrabo/features/tools/config/tool.dart';
import 'package:imrabo/features/tools/config/tool_result.dart';

const _permissionSchema = {
  'type': 'object',
  'properties': {
    'permission': {
      'type': 'string',
      'enum': ['notifications', 'microphone', 'camera', 'photos', 'storage'],
    },
  },
  'required': ['permission'],
};

class CheckPermissionTool implements Tool {
  final PermissionCapability capability;
  const CheckPermissionTool({required this.capability});
  String get name => 'permission_check';
  String get description => 'Check the current operating-system permission status.';
  Map<String, dynamic> get inputSchema => _permissionSchema;
  Future<ToolResult> execute(Map<String, dynamic> a) async {
    final p = a['permission'];
    if (p is! String) return const ToolResult.failure('permission is required.');
    try { return ToolResult.success({'permission': p, 'status': (await capability.check(p)).name, 'granted': await capability.isGranted(p)}); }
    catch (e) { return ToolResult.failure('Unable to check permission: $e'); }
  }
}

class RequestPermissionTool implements Tool {
  final PermissionCapability capability;
  const RequestPermissionTool({required this.capability});
  String get name => 'permission_request';
  String get description => 'Request an operating-system permission from the user.';
  Map<String, dynamic> get inputSchema => _permissionSchema;
  Future<ToolResult> execute(Map<String, dynamic> a) async {
    final p = a['permission'];
    if (p is! String) return const ToolResult.failure('permission is required.');
    try { return ToolResult.success({'permission': p, 'status': (await capability.request(p)).name}); }
    catch (e) { return ToolResult.failure('Unable to request permission: $e'); }
  }
}

class OpenAppSettingsTool implements Tool {
  final PermissionCapability capability;
  const OpenAppSettingsTool({required this.capability});
  String get name => 'permission_open_settings';
  String get description => 'Open the operating-system settings page for this app.';
  Map<String, dynamic> get inputSchema => const {'type': 'object', 'properties': {}};
  Future<ToolResult> execute(Map<String, dynamic> a) async {
    await capability.openSettings();
    return const ToolResult.success({'opened': true});
  }
}

class PermissionToolSet {
  final PermissionCapability capability;
  const PermissionToolSet({required this.capability});
  List<Tool> get tools => [
    CheckPermissionTool(capability: capability),
    RequestPermissionTool(capability: capability),
    OpenAppSettingsTool(capability: capability),
  ];
}
