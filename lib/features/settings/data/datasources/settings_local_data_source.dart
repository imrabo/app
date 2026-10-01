import 'dart:convert';

import 'package:imrabo/features/settings/data/enums/llm_provider_type_enum.dart';
import 'package:imrabo/features/settings/data/enums/theme_mode_enum.dart';
import 'package:sqflite/sqflite.dart';

import '../../../../core/storage/database.dart';
import '../models/settings_model.dart';
import 'settings_local_data_source.dart';

class SettingsLocalDataSource {
  static const int _settingsId = 1;

  final AppDatabase database;

  SettingsLocalDataSource({required this.database});

  @override
  Future<SettingsModel> getSettings() async {
    final db = await database.database;

    final rows = await db.query(
      'settings',
      where: 'id = ?',
      whereArgs: [_settingsId],
      limit: 1,
    );

    if (rows.isEmpty) {
      final settings = _defaultSettings();

      await saveSettings(settings);

      return settings;
    }

    return _fromRow(rows.first);
  }

  @override
  Future<void> saveSettings(SettingsModel settings) async {
    final db = await database.database;

    await db.insert(
      'settings',
      _toRow(settings),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> updateSettings(SettingsModel settings) async {
    final db = await database.database;

    await db.update(
      'settings',
      _toRow(settings),
      where: 'id = ?',
      whereArgs: [_settingsId],
    );
  }

  @override
  Future<void> clearSettings() async {
    final db = await database.database;

    await db.delete('settings', where: 'id = ?', whereArgs: [_settingsId]);
  }

  Map<String, dynamic> _toRow(SettingsModel settings) {
    final json = settings.toJson();

    return {
      'id': _settingsId,
      'theme_mode': json['themeMode'],
      'llm_provider': json['llmProvider'],
      'llm_base_url': json['llmBaseUrl'],
      'llm_model': json['llmModel'],
      'enable_memory': (json['enableMemory'] as bool) ? 1 : 0,
      'enable_notifications': (json['enableNotifications'] as bool) ? 1 : 0,
      'metadata': json['metadata'] != null
          ? jsonEncode(json['metadata'])
          : null,
    };
  }

  SettingsModel _fromRow(Map<String, dynamic> row) {
    return SettingsModel.fromJson({
      'themeMode': row['theme_mode'],
      'llmProvider': row['llm_provider'],
      'llmBaseUrl': row['llm_base_url'],
      'llmModel': row['llm_model'],
      'enableMemory': (row['enable_memory'] as int) == 1,
      'enableNotifications': (row['enable_notifications'] as int) == 1,
      'metadata': row['metadata'] != null
          ? jsonDecode(row['metadata'] as String)
          : null,
    });
  }

  SettingsModel _defaultSettings() {
    return const SettingsModel(
      themeMode: ThemeModeType.system,
      llmProvider: LlmProviderType.openaiCompatible,
      llmBaseUrl: null,
      llmModel: null,
      enableMemory: true,
      enableNotifications: true,
    );
  }
}
