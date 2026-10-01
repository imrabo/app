import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import '../../../../core/storage/database.dart';
import '../models/chat_message_model.dart';
import '../models/conversation_model.dart';
import '../models/tool_execution_model.dart';

class ChatLocalDataSource {
  final AppDatabase database;

  ChatLocalDataSource({required this.database});

  @override
  Future<List<ConversationModel>> getConversations() async {
    final db = await database.database;

    final rows = await db.query(
      'conversations',
      orderBy: 'last_message_at DESC, created_at DESC',
    );

    return rows.map(ConversationModel.fromJson).toList();
  }

  @override
  Future<ConversationModel?> getConversation(String conversationId) async {
    final db = await database.database;

    final rows = await db.query(
      'conversations',
      where: 'id = ?',
      whereArgs: [conversationId],
      limit: 1,
    );

    if (rows.isEmpty) {
      return null;
    }

    return ConversationModel.fromJson(rows.first);
  }

  @override
  Future<List<ChatMessageModel>> getConversationMessages(
    String conversationId,
  ) async {
    final db = await database.database;

    final rows = await db.query(
      'chat_messages',
      where: 'conversation_id = ?',
      whereArgs: [conversationId],
      orderBy: 'created_at ASC',
    );

    return rows.map(ChatMessageModel.fromJson).toList();
  }

  @override
  Future<void> saveConversation(ConversationModel conversation) async {
    final db = await database.database;

    await db.insert(
      'conversations',
      _conversationToRow(conversation),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> deleteConversation(String conversationId) async {
    final db = await database.database;

    await db.delete(
      'conversations',
      where: 'id = ?',
      whereArgs: [conversationId],
    );
  }

  @override
  Future<void> saveMessage(ChatMessageModel message) async {
    final db = await database.database;

    await db.insert(
      'chat_messages',
      _messageToRow(message),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> saveToolExecution(ToolExecutionModel execution) async {
    final db = await database.database;

    await db.insert(
      'tool_executions',
      _toolExecutionToRow(execution),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Map<String, dynamic> _conversationToRow(ConversationModel conversation) {
    final json = conversation.toJson();

    return {
      'id': json['id'],
      'title': json['title'],
      'created_at': json['createdAt'],
      'updated_at': json['updatedAt'],
      'last_message_at': json['lastMessageAt'],
      'metadata': json['metadata'] != null
          ? jsonEncode(json['metadata'])
          : null,
    };
  }

  Map<String, dynamic> _messageToRow(ChatMessageModel message) {
    final json = message.toJson();

    return {
      'id': json['id'],
      'conversation_id': json['conversationId'],
      'content': json['content'],
      'type': json['type'],
      'created_at': json['createdAt'],
      'updated_at': json['updatedAt'],
      'metadata': json['metadata'] != null
          ? jsonEncode(json['metadata'])
          : null,
    };
  }

  Map<String, dynamic> _toolExecutionToRow(ToolExecutionModel execution) {
    final json = execution.toJson();

    return {
      'id': json['id'],
      'conversation_id': json['conversationId'],
      'message_id': json['messageId'],
      'tool_name': json['toolName'],
      'arguments': jsonEncode(json['arguments']),
      'result': json['result'] != null ? jsonEncode(json['result']) : null,
      'error': json['error'],
      'started_at': json['startedAt'],
      'completed_at': json['completedAt'],
    };
  }
}
