import 'package:imrabo/core/services/secure_storage/secure_storage_service.dart';
import 'package:imrabo/core/storage/database.dart';
import 'package:sqflite/sqflite.dart';

/// Stores non-secret LLM profile fields in SQLite and API keys in secure storage.
class LlmConfigLocalDataSource {
  final AppDatabase database;
  final SecureStorageService secureStorage;

  const LlmConfigLocalDataSource({
    required this.database,
    required this.secureStorage,
  });

  Future<List<Map<String, Object?>>> getConfigs() async {
    final db = await database.database;
    return db.query('llm_configs', orderBy: 'is_active DESC, updated_at DESC');
  }

  Future<String?> getApiKey(String id) {
    return secureStorage.read(key: _apiKeyKey(id));
  }

  Future<void> saveConfig({
    required String id,
    required String name,
    required String provider,
    required String baseUrl,
    required String model,
    String? apiKey,
  }) async {
    final db = await database.database;
    final now = DateTime.now().toIso8601String();
    final existing = await db.query(
      'llm_configs',
      columns: ['created_at', 'is_active'],
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    final wasActive = existing.isNotEmpty && existing.first['is_active'] == 1;

    await db.insert(
      'llm_configs',
      {
        'id': id,
        'name': name.trim(),
        'provider': provider,
        'base_url': baseUrl.trim().isEmpty ? null : baseUrl.trim(),
        'model': model.trim(),
        'is_active': existing.isEmpty ? 0 : existing.first['is_active'],
        'created_at': existing.isEmpty ? now : existing.first['created_at'],
        'updated_at': now,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    if (apiKey != null && apiKey.trim().isNotEmpty) {
      await secureStorage.write(
        key: _apiKeyKey(id),
        value: apiKey.trim(),
      );
    }

    // Editing the active profile must immediately keep the legacy runtime
    // settings and API-key compatibility bridge in sync.
    if (wasActive) {
      await activateConfig(id);
    }
  }

  Future<void> activateConfig(String id) async {
    final db = await database.database;
    final rows = await db.query(
      'llm_configs',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) {
      throw StateError('The selected LLM configuration no longer exists.');
    }

    final profile = rows.first;
    final apiKey = await getApiKey(id);
    final now = DateTime.now().toIso8601String();

    await db.transaction((txn) async {
      await txn.update('llm_configs', {'is_active': 0});
      await txn.update(
        'llm_configs',
        {'is_active': 1, 'updated_at': now},
        where: 'id = ?',
        whereArgs: [id],
      );

      final legacySettings = await txn.query(
        'settings',
        columns: ['id'],
        where: 'id = ?',
        whereArgs: ['1'],
        limit: 1,
      );
      final values = {
        'llm_provider': profile['provider'],
        'llm_base_url': profile['base_url'],
        'llm_model': profile['model'],
        'updated_at': now,
      };

      if (legacySettings.isEmpty) {
        await txn.insert('settings', {
          'id': '1',
          'theme_mode': 'system',
          ...values,
          'enable_memory': 1,
          'enable_notifications': 1,
          'metadata': null,
        });
      } else {
        await txn.update(
          'settings',
          values,
          where: 'id = ?',
          whereArgs: ['1'],
        );
      }
    });

    // The current agent runtime still reads the legacy key. Keep that
    // compatibility bridge until all chat clients use profile IDs directly.
    if (apiKey == null || apiKey.isEmpty) {
      await secureStorage.delete(key: 'llm_api_key');
    } else {
      await secureStorage.write(key: 'llm_api_key', value: apiKey);
    }
  }

  Future<void> deleteConfig(String id) async {
    final db = await database.database;
    final current = await db.query(
      'llm_configs',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (current.isEmpty) return;

    if (current.first['is_active'] == 1) {
      final alternatives = await db.query(
        'llm_configs',
        where: 'id != ?',
        whereArgs: [id],
        orderBy: 'updated_at DESC',
        limit: 1,
      );
      if (alternatives.isEmpty) {
        throw StateError(
          'Add or activate another configuration before deleting the active one.',
        );
      }
      await activateConfig(alternatives.first['id'].toString());
    }

    await db.delete('llm_configs', where: 'id = ?', whereArgs: [id]);
    await secureStorage.delete(key: _apiKeyKey(id));
  }

  String _apiKeyKey(String id) => 'llm_config_api_key_$id';
}
