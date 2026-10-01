import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import '../../../../core/storage/database.dart';
import '../models/memory_model.dart';

class MemoryLocalDataSource {
  final AppDatabase database;

  MemoryLocalDataSource({required this.database});

  @override
  Future<List<MemoryModel>> getMemories() async {
    final db = await database.database;

    final rows = await db.query('memories', orderBy: 'created_at DESC');

    return rows.map(_fromRow).toList();
  }

  @override
  Future<MemoryModel?> getMemory(String memoryId) async {
    final db = await database.database;

    final rows = await db.query(
      'memories',
      where: 'id = ?',
      whereArgs: [memoryId],
      limit: 1,
    );

    if (rows.isEmpty) {
      return null;
    }

    return _fromRow(rows.first);
  }

  @override
  Future<List<MemoryModel>> searchMemories(String query) async {
    final db = await database.database;

    final rows = await db.query(
      'memories',
      where: 'content LIKE ?',
      whereArgs: ['%$query%'],
      orderBy: 'created_at DESC',
    );

    return rows.map(_fromRow).toList();
  }

  @override
  Future<void> saveMemory(MemoryModel memory) async {
    final db = await database.database;

    await db.insert(
      'memories',
      _toRow(memory),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> updateMemory(MemoryModel memory) async {
    final db = await database.database;

    await db.update(
      'memories',
      _toRow(memory),
      where: 'id = ?',
      whereArgs: [memory.id],
    );
  }

  @override
  Future<void> deleteMemory(String memoryId) async {
    final db = await database.database;

    await db.delete('memories', where: 'id = ?', whereArgs: [memoryId]);
  }

  @override
  Future<void> clearMemories() async {
    final db = await database.database;

    await db.delete('memories');
  }

  Map<String, dynamic> _toRow(MemoryModel memory) {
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
  }

  MemoryModel _fromRow(Map<String, dynamic> row) {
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
  }
}
