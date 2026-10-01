import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import '../../../../core/storage/database.dart';
import '../models/connection_model.dart';

class ConnectionsLocalDataSource {
  final AppDatabase database;

  ConnectionsLocalDataSource({required this.database});

  @override
  Future<List<ConnectionModel>> getConnections() async {
    final db = await database.database;

    final rows = await db.query('connections', orderBy: 'created_at DESC');

    return rows.map(_fromRow).toList();
  }

  @override
  Future<ConnectionModel?> getConnection(String connectionId) async {
    final db = await database.database;

    final rows = await db.query(
      'connections',
      where: 'id = ?',
      whereArgs: [connectionId],
      limit: 1,
    );

    if (rows.isEmpty) {
      return null;
    }

    return _fromRow(rows.first);
  }

  @override
  Future<void> saveConnection(ConnectionModel connection) async {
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
  }

  @override
  Future<void> deleteConnection(String connectionId) async {
    final db = await database.database;

    await db.delete('connections', where: 'id = ?', whereArgs: [connectionId]);
  }

  @override
  Future<void> clearConnections() async {
    final db = await database.database;

    await db.delete('connections');
  }

  ConnectionModel _fromRow(Map<String, dynamic> row) {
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
  }
}
