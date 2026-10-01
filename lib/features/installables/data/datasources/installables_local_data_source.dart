import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import '../../../../core/storage/database.dart';
import '../models/installable_model.dart';

class InstallablesLocalDataSource {
  final AppDatabase database;

  InstallablesLocalDataSource({required this.database});

  @override
  Future<List<InstallableModel>> getInstallables() async {
    final db = await database.database;

    final rows = await db.query('installables', orderBy: 'installed_at DESC');

    return rows.map(_fromRow).toList();
  }

  @override
  Future<InstallableModel?> getInstallable(String installableId) async {
    final db = await database.database;

    final rows = await db.query(
      'installables',
      where: 'id = ?',
      whereArgs: [installableId],
      limit: 1,
    );

    if (rows.isEmpty) {
      return null;
    }

    return _fromRow(rows.first);
  }

  @override
  Future<void> saveInstallable(InstallableModel installable) async {
    final db = await database.database;

    await db.insert(
      'installables',
      _toRow(installable),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> updateInstallable(InstallableModel installable) async {
    final db = await database.database;

    await db.update(
      'installables',
      _toRow(installable),
      where: 'id = ?',
      whereArgs: [installable],
    );
  }

  @override
  Future<void> deleteInstallable(String installableId) async {
    final db = await database.database;

    await db.delete(
      'installables',
      where: 'id = ?',
      whereArgs: [installableId],
    );
  }

  @override
  Future<void> clearInstallables() async {
    final db = await database.database;

    await db.delete('installables');
  }

  Map<String, dynamic> _toRow(InstallableModel installable) {
    final json = installable.toJson();

    return {
      'id': json['id'],
      'name': json['name'],
      'version': json['version'],
      'description': json['description'],
      'type': json['type'],
      'status': json['status'],
      'source': json['source'],
      'manifest': jsonEncode(json['manifest']),
      'installed_at': json['installedAt'],
      'updated_at': json['updatedAt'],
      'metadata': json['metadata'] != null
          ? jsonEncode(json['metadata'])
          : null,
    };
  }

  InstallableModel _fromRow(Map<String, dynamic> row) {
    return InstallableModel.fromJson({
      'id': row['id'],
      'name': row['name'],
      'version': row['version'],
      'description': row['description'],
      'type': row['type'],
      'status': row['status'],
      'source': row['source'],
      'manifest': jsonDecode(row['manifest'] as String),
      'installedAt': row['installed_at'],
      'updatedAt': row['updated_at'],
      'metadata': row['metadata'] != null
          ? jsonDecode(row['metadata'] as String)
          : null,
    });
  }
}
