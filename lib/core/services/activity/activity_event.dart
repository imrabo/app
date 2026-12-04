import 'dart:convert';

class ActivityEvent {
  final String id, conversationId, requestId, type, title, status;
  final DateTime createdAt;
  final Map<String, dynamic> details;
  const ActivityEvent({
    required this.id,
    required this.conversationId,
    required this.requestId,
    required this.type,
    required this.title,
    required this.status,
    required this.createdAt,
    required this.details,
  });

  factory ActivityEvent.fromRow(Map<String, dynamic> row) {
    Map<String, dynamic> details = const {};
    final raw = row['details'];
    if (raw is String && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map) details = Map<String, dynamic>.from(decoded);
      } catch (_) {}
    }
    return ActivityEvent(
      id: row['id'].toString(),
      conversationId: row['conversation_id'].toString(),
      requestId: row['request_id'].toString(),
      type: row['type'].toString(),
      title: row['title'].toString(),
      status: row['status'].toString(),
      createdAt:
          DateTime.tryParse(row['created_at'].toString()) ?? DateTime.now(),
      details: details,
    );
  }
}
