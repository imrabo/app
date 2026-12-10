import 'package:sqflite/sqflite.dart';

import '../../../../core/logging/logger.dart';
import '../../../../core/storage/database.dart';
import '../models/conversation_model.dart';

class ConversationLocalDataSource {
  final AppDatabase database;

  ConversationLocalDataSource({required this.database});

  Future<List<ConversationModel>> getConversations() async {
    final db = await database.database;
    final rows = await db.query(
      'conversations',
      orderBy: 'last_message_at DESC, created_at DESC',
    );
    return rows.map(ConversationModel.fromDatabaseRow).toList();
  }

  Future<ConversationModel?> getConversation(String id) async {
    final db = await database.database;
    final rows = await db.query(
      'conversations',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : ConversationModel.fromDatabaseRow(rows.first);
  }

  Future<void> saveConversation(ConversationModel conversation) async {
    try {
      final db = await database.database;
      await db.insert(
        'conversations',
        conversation.toDatabaseRow(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (error, stackTrace) {
      logger.error(
        'Failed to save conversation',
        metadata: {
          'conversationId': conversation.id,
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );
      rethrow;
    }
  }

  Future<void> updateConversation(ConversationModel conversation) async {
    final db = await database.database;
    final updated = await db.update(
      'conversations',
      conversation.toDatabaseRow(),
      where: 'id = ?',
      whereArgs: [conversation.id],
    );
    if (updated == 0) {
      throw StateError('Conversation not found: ${conversation.id}');
    }
  }

  Future<void> deleteConversation(String id) async {
    final db = await database.database;
    await db.delete('conversations', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> updateLastMessageAt(String id, DateTime timestamp) async {
    final db = await database.database;
    final updated = await db.update(
      'conversations',
      {
        'last_message_at': timestamp.toIso8601String(),
        'updated_at': timestamp.toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
    if (updated == 0) {
      throw StateError('Conversation not found: $id');
    }
  }
}
