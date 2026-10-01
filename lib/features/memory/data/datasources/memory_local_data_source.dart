import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import '../../../../core/logging/logger.dart';
import '../../../../core/storage/database.dart';
import '../models/memory_model.dart';

class MemoryLocalDataSource {
  final AppDatabase database;

  MemoryLocalDataSource({required this.database});

  Future<List<MemoryModel>> getMemories() async {
    logger.debug('Loading memories');

    try {
      final db = await database.database;

      final rows = await db.query('memories', orderBy: 'created_at DESC');

      final memories = rows.map(_fromRow).toList();

      logger.info('Memories loaded', metadata: {'count': memories.length});

      return memories;
    } catch (error, stackTrace) {
      logger.error(
        'Failed to load memories',
        metadata: {
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );

      rethrow;
    }
  }

  Future<MemoryModel?> getMemory(String memoryId) async {
    logger.debug('Loading memory', metadata: {'memoryId': memoryId});

    try {
      final db = await database.database;

      final rows = await db.query(
        'memories',
        where: 'id = ?',
        whereArgs: [memoryId],
        limit: 1,
      );

      if (rows.isEmpty) {
        logger.warning('Memory not found', metadata: {'memoryId': memoryId});

        return null;
      }

      final memory = _fromRow(rows.first);

      logger.info('Memory loaded', metadata: {'memoryId': memoryId});

      return memory;
    } catch (error, stackTrace) {
      logger.error(
        'Failed to load memory',
        metadata: {
          'memoryId': memoryId,
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );

      rethrow;
    }
  }

  Future<List<MemoryModel>> searchMemories(String query) async {
    logger.debug('Searching memories', metadata: {'query': query});

    try {
      final db = await database.database;

      final rows = await db.query(
        'memories',
        where: 'content LIKE ?',
        whereArgs: ['%$query%'],
        orderBy: 'created_at DESC',
      );

      final memories = rows.map(_fromRow).toList();

      logger.info(
        'Memory search completed',
        metadata: {'query': query, 'count': memories.length},
      );

      return memories;
    } catch (error, stackTrace) {
      logger.error(
        'Failed to search memories',
        metadata: {
          'query': query,
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );

      rethrow;
    }
  }

  Future<void> saveMemory(MemoryModel memory) async {
    logger.debug(
      'Saving memory',
      metadata: {
        'memoryId': memory.id,
        'type': memory.type,
        'scope': memory.scope,
      },
    );

    try {
      final db = await database.database;

      await db.insert(
        'memories',
        _toRow(memory),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      logger.info('Memory saved', metadata: {'memoryId': memory.id});
    } catch (error, stackTrace) {
      logger.error(
        'Failed to save memory',
        metadata: {
          'memoryId': memory.id,
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );

      rethrow;
    }
  }

  Future<void> updateMemory(MemoryModel memory) async {
    logger.debug('Updating memory', metadata: {'memoryId': memory.id});

    try {
      final db = await database.database;

      final updatedRows = await db.update(
        'memories',
        _toRow(memory),
        where: 'id = ?',
        whereArgs: [memory.id],
      );

      logger.info(
        'Memory updated',
        metadata: {'memoryId': memory.id, 'updatedRows': updatedRows},
      );
    } catch (error, stackTrace) {
      logger.error(
        'Failed to update memory',
        metadata: {
          'memoryId': memory.id,
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );

      rethrow;
    }
  }

  Future<void> deleteMemory(String memoryId) async {
    logger.debug('Deleting memory', metadata: {'memoryId': memoryId});

    try {
      final db = await database.database;

      final deletedRows = await db.delete(
        'memories',
        where: 'id = ?',
        whereArgs: [memoryId],
      );

      logger.info(
        'Memory deleted',
        metadata: {'memoryId': memoryId, 'deletedRows': deletedRows},
      );
    } catch (error, stackTrace) {
      logger.error(
        'Failed to delete memory',
        metadata: {
          'memoryId': memoryId,
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );

      rethrow;
    }
  }

  Future<void> clearMemories() async {
    logger.warning('Clearing all memories');

    try {
      final db = await database.database;

      final deletedRows = await db.delete('memories');

      logger.info(
        'All memories cleared',
        metadata: {'deletedRows': deletedRows},
      );
    } catch (error, stackTrace) {
      logger.error(
        'Failed to clear memories',
        metadata: {
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );

      rethrow;
    }
  }

  Map<String, dynamic> _toRow(MemoryModel memory) {
    logger.debug(
      'Mapping memory to database row',
      metadata: {'memoryId': memory.id},
    );

    try {
      final json = memory.toJson();

      return {
        'id': json['id'],
        'content': json['content'],
        'type': json['type'],
        'scope': json['scope'],
        'created_at': json['createdAt'],
        'updated_at': json['updatedAt'],
        'metadata': json['metadata'] != null
            ? jsonEncode(json['metadata'])
            : null,
      };
    } catch (error, stackTrace) {
      logger.error(
        'Failed to map memory to database row',
        metadata: {
          'memoryId': memory.id,
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );

      rethrow;
    }
  }

  MemoryModel _fromRow(Map<String, dynamic> row) {
    logger.debug(
      'Mapping memory database row',
      metadata: {'memoryId': row['id']},
    );

    try {
      return MemoryModel.fromJson({
        'id': row['id'],
        'content': row['content'],
        'type': row['type'],
        'scope': row['scope'],
        'createdAt': row['created_at'],
        'updatedAt': row['updated_at'],
        'metadata': row['metadata'] != null
            ? jsonDecode(row['metadata'] as String)
            : null,
      });
    } catch (error, stackTrace) {
      logger.error(
        'Failed to map memory database row',
        metadata: {
          'memoryId': row['id'],
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );

      rethrow;
    }
  }
}
