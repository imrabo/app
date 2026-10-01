import 'package:sqflite/sqflite.dart';

import '../../../../core/logging/logger.dart';
import '../../../../core/storage/database.dart';
import '../models/conversation_model.dart';

class ConversationDataSource {
  final AppDatabase database;

  ConversationDataSource({required this.database});

  Future<List<ConversationModel>> getConversations() async {
    logger.debug('Loading conversations');

    try {
      final db = await database.database;

      final rows = await db.query(
        'conversations',
        orderBy: 'last_message_at DESC, created_at DESC',
      );

      final conversations = rows
          .map(ConversationModel.fromDatabaseRow)
          .toList();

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

      final conversation = ConversationModel.fromDatabaseRow(rows.first);

      logger.info(
        'Conversation loaded',
        metadata: {'conversationId': conversationId},
      );

      return conversation;
    } catch (error) {
      logger.error(
        'Failed to load conversation',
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
        conversation.toDatabaseRow(),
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

      final deletedRows = await db.delete(
        'conversations',
        where: 'id = ?',
        whereArgs: [conversationId],
      );

      if (deletedRows == 0) {
        logger.warning(
          'Conversation not found during delete',
          metadata: {'conversationId': conversationId},
        );

        return;
      }

      logger.info(
        'Conversation deleted',
        metadata: {'conversationId': conversationId},
      );
    } catch (error) {
      logger.error(
        'Failed to delete conversation',
        metadata: {'conversationId': conversationId, 'error': error.toString()},
      );

      rethrow;
    }
  }
}
