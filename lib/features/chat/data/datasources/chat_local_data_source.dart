import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import '../../../../core/storage/database.dart';
import '../models/chat_message_model.dart';
import '../models/tool_execution_model.dart';

class ChatLocalDataSource {
  final AppDatabase database;

  ChatLocalDataSource({required this.database});

  Future<List<ChatMessageModel>> getMessages(String conversationId) async {
    final db = await database.database;
    final rows = await db.query(
      'chat_messages',
      where: 'conversation_id = ?',
      whereArgs: [conversationId],
      orderBy: 'created_at ASC',
    );
    return rows
        .map(
          (row) => ChatMessageModel.fromJson({
            'id': row['id'],
            'conversationId': row['conversation_id'],
            'content': row['content'],
            'type': row['type'],
            'createdAt': row['created_at'],
            'updatedAt': row['updated_at'],
            'metadata': row['metadata'] == null
                ? null
                : jsonDecode(row['metadata'] as String),
          }),
        )
        .toList();
  }

  Future<List<ToolExecutionModel>> getToolExecutions(
    String conversationId,
  ) async {
    final db = await database.database;
    final rows = await db.query(
      'tool_executions',
      where: 'conversation_id = ?',
      whereArgs: [conversationId],
      orderBy: 'started_at ASC',
    );
    return rows
        .map(
          (row) => ToolExecutionModel.fromJson({
            'id': row['id'],
            'conversationId': row['conversation_id'],
            'messageId': row['message_id'],
            'toolName': row['tool_name'],
            'arguments': row['arguments'] == null
                ? {}
                : jsonDecode(row['arguments'] as String),
            'result': row['result'] == null
                ? null
                : jsonDecode(row['result'] as String),
            'error': row['error'],
            'startedAt': row['started_at'],
            'completedAt': row['completed_at'],
          }),
        )
        .toList();
  }

  Future<void> saveMessage(ChatMessageModel message) async {
    final json = message.toJson();
    final db = await database.database;
    await db.insert('chat_messages', {
      'id': json['id'],
      'conversation_id': json['conversationId'],
      'content': json['content'],
      'type': json['type'],
      'created_at': json['createdAt'],
      'updated_at': json['updatedAt'],
      'metadata': json['metadata'] == null
          ? null
          : jsonEncode(json['metadata']),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> saveToolExecution(ToolExecutionModel execution) async {
    final json = execution.toJson();
    final db = await database.database;
    await db.insert('tool_executions', {
      'id': json['id'],
      'conversation_id': json['conversationId'],
      'message_id': json['messageId'],
      'tool_name': json['toolName'],
      'arguments': jsonEncode(json['arguments']),
      'result': json['result'] == null ? null : jsonEncode(json['result']),
      'error': json['error'],
      'started_at': json['startedAt'],
      'completed_at': json['completedAt'],
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}
