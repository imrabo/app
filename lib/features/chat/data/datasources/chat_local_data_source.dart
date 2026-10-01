import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import '../../../../core/logging/logger.dart';
import '../../../../core/storage/database.dart';
import '../models/chat_message_model.dart';
import '../models/conversation_model.dart';
import '../models/tool_execution_model.dart';

class ChatLocalDataSource {
  final AppDatabase database;

  ChatLocalDataSource({required this.database});

  Future<List<ConversationModel>> getConversations() async {
    logger.debug('Loading conversations');

    try {
      final db = await database.database;

      final rows = await db.query(
        'conversations',
        orderBy: 'last_message_at DESC, created_at DESC',
      );

      final conversations = rows.map(ConversationModel.fromJson).toList();

      logger.info(
        'Conversations loaded',
        metadata: {'count': conversations.length},
      );

      return conversations;
    } catch (error) {
      logger.error(
        'Failed to load conversations',
        metadata: {'error': error.toString()},
      );

      rethrow;
    }
  }

  Future<ConversationModel?> getConversation(String conversationId) async {
    logger.debug(
      'Loading conversation',
      metadata: {'conversationId': conversationId},
    );

    try {
      final db = await database.database;

      final rows = await db.query(
        'conversations',
        where: 'id = ?',
        whereArgs: [conversationId],
        limit: 1,
      );

      if (rows.isEmpty) {
        logger.warning(
          'Conversation not found',
          metadata: {'conversationId': conversationId},
        );

        return null;
      }

      logger.info(
        'Conversation loaded',
        metadata: {'conversationId': conversationId},
      );

      return ConversationModel.fromJson(rows.first);
    } catch (error) {
      logger.error(
        'Failed to load conversation',
        metadata: {'conversationId': conversationId, 'error': error.toString()},
      );

      rethrow;
    }
  }

  Future<List<ChatMessageModel>> getConversationMessages(
    String conversationId,
  ) async {
    logger.debug(
      'Loading conversation messages',
      metadata: {'conversationId': conversationId},
    );

    try {
      final db = await database.database;

      final rows = await db.query(
        'chat_messages',
        where: 'conversation_id = ?',
        whereArgs: [conversationId],
        orderBy: 'created_at ASC',
      );

      final messages = rows.map(ChatMessageModel.fromJson).toList();

      logger.info(
        'Conversation messages loaded',
        metadata: {'conversationId': conversationId, 'count': messages.length},
      );

      return messages;
    } catch (error) {
      logger.error(
        'Failed to load conversation messages',
        metadata: {'conversationId': conversationId, 'error': error.toString()},
      );

      rethrow;
    }
  }

  Future<void> saveConversation(ConversationModel conversation) async {
    logger.debug(
      'Saving conversation',
      metadata: {
        'conversationId': conversation.id,
        'title': conversation.title,
      },
    );

    try {
      final db = await database.database;

      await db.insert(
        'conversations',
        _conversationToRow(conversation),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      logger.info(
        'Conversation saved',
        metadata: {'conversationId': conversation.id},
      );
    } catch (error) {
      logger.error(
        'Failed to save conversation',
        metadata: {
          'conversationId': conversation.id,
          'error': error.toString(),
        },
      );

      rethrow;
    }
  }

  Future<void> deleteConversation(String conversationId) async {
    logger.debug(
      'Deleting conversation',
      metadata: {'conversationId': conversationId},
    );

    try {
      final db = await database.database;

      final deletedCount = await db.delete(
        'conversations',
        where: 'id = ?',
        whereArgs: [conversationId],
      );

      logger.info(
        'Conversation deleted',
        metadata: {
          'conversationId': conversationId,
          'deletedRows': deletedCount,
        },
      );
    } catch (error) {
      logger.error(
        'Failed to delete conversation',
        metadata: {'conversationId': conversationId, 'error': error.toString()},
      );

      rethrow;
    }
  }

  Future<void> saveMessage(ChatMessageModel message) async {
    logger.debug(
      'Saving chat message',
      metadata: {
        'messageId': message.id,
        'conversationId': message.conversationId,
        'type': message.type.name,
      },
    );

    try {
      final db = await database.database;

      await db.insert(
        'chat_messages',
        _messageToRow(message),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      logger.info(
        'Chat message saved',
        metadata: {
          'messageId': message.id,
          'conversationId': message.conversationId,
          'type': message.type.name,
        },
      );
    } catch (error) {
      logger.error(
        'Failed to save chat message',
        metadata: {
          'messageId': message.id,
          'conversationId': message.conversationId,
          'error': error.toString(),
        },
      );

      rethrow;
    }
  }

  Future<void> saveToolExecution(ToolExecutionModel execution) async {
    logger.debug(
      'Saving tool execution',
      metadata: {
        'executionId': execution.id,
        'conversationId': execution.conversationId,
        'toolName': execution.toolName,
      },
    );

    try {
      final db = await database.database;

      await db.insert(
        'tool_executions',
        _toolExecutionToRow(execution),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      logger.info(
        'Tool execution saved',
        metadata: {'executionId': execution.id, 'toolName': execution.toolName},
      );
    } catch (error) {
      logger.error(
        'Failed to save tool execution',
        metadata: {
          'executionId': execution.id,
          'toolName': execution.toolName,
          'error': error.toString(),
        },
      );

      rethrow;
    }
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
