import 'dart:convert';

import 'package:imrabo/core/storage/database.dart';
import 'package:sqflite/sqflite.dart';

import '../../domain/entities/sub_agent_definition.dart';

class SubAgentLocalDataSource {
  final AppDatabase database;
  const SubAgentLocalDataSource({required this.database});
  Future<List<SubAgentDefinition>> getAll() async {
    final db = await database.database;
    final rows = await db.query(
      'sub_agents',
      orderBy: 'name COLLATE NOCASE ASC',
    );
    return rows.map(_fromRow).toList(growable: false);
  }

  Future<SubAgentDefinition?> getById(String id) async {
    final db = await database.database;
    final rows = await db.query(
      'sub_agents',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : _fromRow(rows.first);
  }

  Future<void> upsert(SubAgentDefinition agent) async {
    final db = await database.database;
    await db.insert(
      'sub_agents',
      _toRow(agent),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> delete(String id) async {
    final db = await database.database;
    await db.delete('sub_agents', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> setEnabled(String id, bool enabled) async {
    final db = await database.database;
    await db.update(
      'sub_agents',
      {
        'enabled': enabled ? 1 : 0,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Map<String, Object?> _toRow(SubAgentDefinition a) => {
    'id': a.id,
    'name': a.name,
    'description': a.description,
    'instructions': a.instructions,
    'config_json': jsonEncode(a.toJson()),
    'enabled': a.enabled ? 1 : 0,
    'schema_version': a.schemaVersion,
    'created_at': a.createdAt.toIso8601String(),
    'updated_at': a.updatedAt.toIso8601String(),
  };
  SubAgentDefinition _fromRow(Map<String, Object?> row) {
    final a = SubAgentDefinition.fromJson(
      jsonDecode(row['config_json']! as String) as Map<String, dynamic>,
    );
    return a.copyWith(enabled: (row['enabled'] as int? ?? 1) == 1);
  }
}
