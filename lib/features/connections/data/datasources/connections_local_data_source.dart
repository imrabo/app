import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import '../../../../core/logging/logger.dart';
import '../../../../core/storage/database.dart';
import '../models/connection_model.dart';

class ConnectionsLocalDataSource {
  final AppDatabase database;

  ConnectionsLocalDataSource({required this.database});

  Future<List<ConnectionModel>> getConnections() async {
    logger.debug('Loading connections');

    try {
      final db = await database.database;

      final rows = await db.query('connections', orderBy: 'created_at DESC');

      final connections = rows.map(_fromRow).toList();

      logger.info(
        'Connections loaded',
        metadata: {'count': connections.length},
      );

      return connections;
    } catch (error, stackTrace) {
      logger.error(
        'Failed to load connections',
        metadata: {
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );

      rethrow;
    }
  }

  Future<ConnectionModel?> getConnection(String connectionId) async {
    logger.debug(
      'Loading connection',
      metadata: {'connectionId': connectionId},
    );

    try {
      final db = await database.database;

      final rows = await db.query(
        'connections',
        where: 'id = ?',
        whereArgs: [connectionId],
        limit: 1,
      );

      if (rows.isEmpty) {
        logger.warning(
          'Connection not found',
          metadata: {'connectionId': connectionId},
        );

        return null;
      }

      final connection = _fromRow(rows.first);

      logger.info(
        'Connection loaded',
        metadata: {'connectionId': connectionId},
      );

      return connection;
    } catch (error, stackTrace) {
      logger.error(
        'Failed to load connection',
        metadata: {
          'connectionId': connectionId,
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );

      rethrow;
    }
  }

  Future<void> saveConnection(ConnectionModel connection) async {
    logger.debug(
      'Saving connection',
      metadata: {
        'connectionId': connection.id,
        'name': connection.name,
        'type': connection.type,
        'status': connection.status,
      },
    );

    try {
      final db = await database.database;

      final json = connection.toJson();

      await db.insert('connections', {
        'id': json['id'],
        'name': json['name'],
        'type': json['type'],
        'status': json['status'],
        'config': jsonEncode(json['config']),
        'created_at': json['createdAt'],
        'updated_at': json['updatedAt'],
        'metadata': json['metadata'] != null
            ? jsonEncode(json['metadata'])
            : null,
      }, conflictAlgorithm: ConflictAlgorithm.replace);

      logger.info(
        'Connection saved',
        metadata: {'connectionId': connection.id, 'name': connection.name},
      );
    } catch (error, stackTrace) {
      logger.error(
        'Failed to save connection',
        metadata: {
          'connectionId': connection.id,
          'name': connection.name,
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );

      rethrow;
    }
  }

  Future<void> deleteConnection(String connectionId) async {
    logger.debug(
      'Deleting connection',
      metadata: {'connectionId': connectionId},
    );

    try {
      final db = await database.database;

      final deleted = await db.delete(
        'connections',
        where: 'id = ?',
        whereArgs: [connectionId],
      );

      logger.info(
        'Connection deleted',
        metadata: {'connectionId': connectionId, 'deletedRows': deleted},
      );
    } catch (error, stackTrace) {
      logger.error(
        'Failed to delete connection',
        metadata: {
          'connectionId': connectionId,
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );

      rethrow;
    }
  }

  Future<void> clearConnections() async {
    logger.warning('Clearing all connections');

    try {
      final db = await database.database;

      final deleted = await db.delete('connections');

      logger.info(
        'All connections cleared',
        metadata: {'deletedRows': deleted},
      );
    } catch (error, stackTrace) {
      logger.error(
        'Failed to clear connections',
        metadata: {
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );

      rethrow;
    }
  }

  ConnectionModel _fromRow(Map<String, dynamic> row) {
    logger.debug(
      'Mapping connection database row',
      metadata: {'connectionId': row['id']},
    );

    try {
      return ConnectionModel.fromJson({
        'id': row['id'],
        'name': row['name'],
        'type': row['type'],
        'status': row['status'],
        'config': jsonDecode(row['config'] as String),
        'createdAt': row['created_at'],
        'updatedAt': row['updated_at'],
        'metadata': row['metadata'] != null
            ? jsonDecode(row['metadata'] as String)
            : null,
      });
    } catch (error, stackTrace) {
      logger.error(
        'Failed to map connection database row',
        metadata: {
          'connectionId': row['id'],
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );

      rethrow;
    }
  }
}
