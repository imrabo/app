import 'package:imrabo/features/tools/builtin/notifications/notification_capability.dart';
import 'package:imrabo/features/tools/config/tool.dart';
import 'package:imrabo/features/tools/config/tool_result.dart';

class RequestNotificationPermissionTool implements Tool {
  final NotificationCapability capability;
  const RequestNotificationPermissionTool({required this.capability});
  @override
  String get name => 'notifications_request_permission';
  @override
  String get description => 'Request operating-system notification permission.';
  @override
  Map<String, dynamic> get inputSchema => const {
    'type': 'object',
    'properties': {},
  };
  @override
  Future<ToolResult> execute(Map<String, dynamic> a) async {
    await capability.requestPermission();
    return const ToolResult.success({'requested': true});
  }
}

class ShowNotificationTool implements Tool {
  final NotificationCapability capability;
  const ShowNotificationTool({required this.capability});
  @override
  String get name => 'notification_show';
  @override
  String get description => 'Show a local notification immediately.';
  @override
  Map<String, dynamic> get inputSchema => const {
    'type': 'object',
    'properties': {
      'id': {'type': 'string'},
      'title': {'type': 'string'},
      'body': {'type': 'string'},
      'payload': {'type': 'string'},
    },
    'required': ['id', 'title', 'body'],
  };
  @override
  Future<ToolResult> execute(Map<String, dynamic> a) async {
    final id = a['id'];
    final title = a['title'];
    final body = a['body'];
    if (id is! String ||
        id.trim().isEmpty ||
        title is! String ||
        title.trim().isEmpty ||
        body is! String ||
        body.trim().isEmpty) {
      return const ToolResult.failure('id, title, and body are required.');
    }
    await capability.show(
      id: id,
      title: title,
      body: body,
      payload: a['payload'] as String?,
    );
    return ToolResult.success({'shown': true, 'id': id});
  }
}

class ScheduleNotificationTool implements Tool {
  final NotificationCapability capability;
  const ScheduleNotificationTool({required this.capability});
  @override
  String get name => 'notification_schedule';
  @override
  String get description =>
      'Schedule a local notification for a future ISO-8601 timestamp.';
  @override
  Map<String, dynamic> get inputSchema => const {
    'type': 'object',
    'properties': {
      'id': {'type': 'string'},
      'title': {'type': 'string'},
      'body': {'type': 'string'},
      'scheduledAt': {'type': 'string', 'format': 'date-time'},
      'payload': {'type': 'string'},
    },
    'required': ['id', 'title', 'body', 'scheduledAt'],
  };
  @override
  Future<ToolResult> execute(Map<String, dynamic> a) async {
    final id = a['id'];
    final title = a['title'];
    final body = a['body'];
    final rawDate = a['scheduledAt'];
    if (id is! String ||
        id.trim().isEmpty ||
        title is! String ||
        title.trim().isEmpty ||
        body is! String ||
        body.trim().isEmpty ||
        rawDate is! String ||
        rawDate.trim().isEmpty) {
      return const ToolResult.failure(
        'id, title, body, and scheduledAt are required.',
      );
    }
    final date = DateTime.tryParse(rawDate);
    if (date == null || !date.isAfter(DateTime.now())) {
      return const ToolResult.failure(
        'scheduledAt must be a future ISO-8601 timestamp.',
      );
    }
    await capability.schedule(
      id: id,
      title: title,
      body: body,
      scheduledAt: date,
      payload: a['payload'] as String?,
    );
    return ToolResult.success({
      'scheduled': true,
      'id': id,
      'scheduledAt': date.toIso8601String(),
    });
  }
}

class CancelNotificationTool implements Tool {
  final NotificationCapability capability;
  const CancelNotificationTool({required this.capability});
  @override
  String get name => 'notification_cancel';
  @override
  String get description => 'Cancel a scheduled local notification by ID.';
  @override
  Map<String, dynamic> get inputSchema => const {
    'type': 'object',
    'properties': {
      'id': {'type': 'string'},
    },
    'required': ['id'],
  };
  @override
  Future<ToolResult> execute(Map<String, dynamic> a) async {
    final id = a['id'];
    if (id is! String || id.isEmpty) {
      return const ToolResult.failure('id is required.');
    }
    await capability.cancel(id);
    return ToolResult.success({'cancelled': true, 'id': id});
  }
}

class CancelAllNotificationsTool implements Tool {
  final NotificationCapability capability;
  const CancelAllNotificationsTool({required this.capability});
  @override
  String get name => 'notifications_cancel_all';
  @override
  String get description =>
      'Cancel all local notifications scheduled by the app.';
  @override
  Map<String, dynamic> get inputSchema => const {
    'type': 'object',
    'properties': {},
  };
  @override
  Future<ToolResult> execute(Map<String, dynamic> a) async {
    await capability.cancelAll();
    return const ToolResult.success({'cancelledAll': true});
  }
}

class NotificationToolSet {
  final NotificationCapability capability;
  const NotificationToolSet({required this.capability});
  List<Tool> get tools => [
    RequestNotificationPermissionTool(capability: capability),
    ShowNotificationTool(capability: capability),
    ScheduleNotificationTool(capability: capability),
    CancelNotificationTool(capability: capability),
    CancelAllNotificationsTool(capability: capability),
  ];
}
