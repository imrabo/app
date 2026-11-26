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
    return rows.map(ChatMessageModel.fromJson).toList();
  }

  Future<List<ToolExecutionModel>> getToolExecutions(String conversationId) async {\n    final db = await database.database;\n    final rows = await db.query(\n      'tool_executions',\n      where: 'conversation_id = ?',\n      whereArgs: [conversationId],\n      orderBy: 'started_at ASC',\n    );\n    return rows.map((row) => ToolExecutionModel.fromJson({\n      'id': row['id'],\n      'conversationId': row['conversation_id'],\n      'messageId': row['message_id'],\n      'toolName': row['tool_name'],\n      'arguments': row['arguments'] == null ? {} : jsonDecode(row['arguments'] as String),\n      'result': row['result'] == null ? null : jsonDecode(row['result'] as String),\n      'error': row['error'],\n      'startedAt': row['started_at'],\n      'completedAt': row['completed_at'],\n    })).toList();\n  }\n\n  Future<void> saveMessage(ChatMessageModel message) async {
    final json = message.toJson();
    final db = await database.database;
    await db.insert(
      'chat_messages',
      {
        'id': json['id'],
        'conversation_id': json['conversationId'],
        'content': json['content'],
        'type': json['type'],
        'created_at': json['createdAt'],
        'updated_at': json['updatedAt'],
        'metadata': json['metadata'] == null
            ? null
            : jsonEncode(json['metadata']),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> saveToolExecution(ToolExecutionModel execution) async {
    final json = execution.toJson();
    final db = await database.database;
    await db.insert(
      'tool_executions',
      {
        'id': json['id'],
        'conversation_id': json['conversationId'],
        'message_id': json['messageId'],
        'tool_name': json['toolName'],
        'arguments': jsonEncode(json['arguments']),
        'result': json['result'] == null ? null : jsonEncode(json['result']),
        'error': json['error'],
        'started_at': json['startedAt'],
        'completed_at': json['completedAt'],
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
