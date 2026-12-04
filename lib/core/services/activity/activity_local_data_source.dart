import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import '../../storage/database.dart';
import 'activity_event.dart';

class ActivityLocalDataSource {
  final AppDatabase database;
  const ActivityLocalDataSource({required this.database});
  Future<void> record({
    required String conversationId,
    required String requestId,
    required String type,
    required String title,
    String status = 'info',
    Map<String, dynamic> details = const {},
  }) async {
    if (conversationId.isEmpty) return;
    final db = await database.database;
    const secrets = {
      'token',
      'api_key',
      'apikey',
      'authorization',
      'password',
      'secret',
      'access_token',
      'refresh_token',
    };
    dynamic clean(dynamic v, [String k = '']) {
      if (secrets.contains(k.toLowerCase())) return '[REDACTED]';
      if (v is Map) {
        return v.map((a, b) => MapEntry(a.toString(), clean(b, a.toString())));
      }
      if (v is List) return v.map((x) => clean(x)).toList();
      if (v is String && v.length > 12000) return '${v.substring(0, 12000)}…';
      return v;
    }

    await db.insert('activity_events', {
      'id': '${DateTime.now().microsecondsSinceEpoch}-${Object().hashCode}',
      'conversation_id': conversationId,
      'request_id': requestId,
      'type': type,
      'title': title,
      'status': status,
      'created_at': DateTime.now().toIso8601String(),
      'details': jsonEncode(clean(details)),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<ActivityEvent>> list({String type = 'all'}) async {
    final db = await database.database;
    final rows = await db.query(
      'activity_events',
      where: type == 'all' ? null : 'type = ?',
      whereArgs: type == 'all' ? null : [type],
      orderBy: 'created_at DESC',
      limit: 1000,
    );
    return rows.map(ActivityEvent.fromRow).toList();
  }

  Future<void> clear() async {
    await (await database.database).delete('activity_events');
  }
}
