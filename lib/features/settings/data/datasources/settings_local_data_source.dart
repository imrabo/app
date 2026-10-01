import 'dart:convert';

import 'package:imrabo/core/logging/logger.dart';
import 'package:imrabo/features/settings/data/enums/llm_provider_type_enum.dart';
import 'package:imrabo/features/settings/data/enums/theme_mode_enum.dart';
import 'package:sqflite/sqflite.dart';

import '../../../../core/storage/database.dart';
import '../models/settings_model.dart';

class SettingsLocalDataSource {
  static const int _settingsId = 1;

  final AppDatabase database;

  SettingsLocalDataSource({required this.database});

  Future<SettingsModel> getSettings() async {
    logger.debug('Loading application settings');

    try {
      final db = await database.database;

      final rows = await db.query(
        'settings',
        where: 'id = ?',
        whereArgs: [_settingsId],
        limit: 1,
      );

      if (rows.isEmpty) {
        logger.info(
          'No settings found, creating default settings',
          metadata: {'settingsId': _settingsId},
        );

        final settings = _defaultSettings();

        await saveSettings(settings);

        logger.info('Default settings created');

        return settings;
      }

      final settings = _fromRow(rows.first);

      logger.info(
        'Settings loaded',
        metadata: {
          'settingsId': _settingsId,
          'llmProvider': settings.llmProvider.name,
          'llmModel': settings.llmModel,
          'themeMode': settings.themeMode.name,
          'enableMemory': settings.enableMemory,
          'enableNotifications': settings.enableNotifications,
        },
      );

      return settings;
    } catch (error, stackTrace) {
      logger.error(
        'Failed to load settings',
        metadata: {
          'settingsId': _settingsId,
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );

      rethrow;
    }
  }

  Future<void> saveSettings(SettingsModel settings) async {
    logger.debug(
      'Saving settings',
      metadata: {
        'settingsId': _settingsId,
        'llmProvider': settings.llmProvider.name,
        'llmModel': settings.llmModel,
        'themeMode': settings.themeMode.name,
      },
    );

    try {
      final db = await database.database;

      await db.insert(
        'settings',
        _toRow(settings),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      logger.info('Settings saved', metadata: {'settingsId': _settingsId});
    } catch (error, stackTrace) {
      logger.error(
        'Failed to save settings',
        metadata: {
          'settingsId': _settingsId,
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );

      rethrow;
    }
  }

  Future<void> updateSettings(SettingsModel settings) async {
    logger.debug(
      'Updating settings',
      metadata: {
        'settingsId': _settingsId,
        'llmProvider': settings.llmProvider.name,
        'llmModel': settings.llmModel,
        'themeMode': settings.themeMode.name,
        'enableMemory': settings.enableMemory,
        'enableNotifications': settings.enableNotifications,
      },
    );

    try {
      final db = await database.database;

      final updatedRows = await db.update(
        'settings',
        _toRow(settings),
        where: 'id = ?',
        whereArgs: [_settingsId],
      );

      logger.info(
        'Settings updated',
        metadata: {'settingsId': _settingsId, 'updatedRows': updatedRows},
      );
    } catch (error, stackTrace) {
      logger.error(
        'Failed to update settings',
        metadata: {
          'settingsId': _settingsId,
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );

      rethrow;
    }
  }

  Future<void> clearSettings() async {
    logger.warning(
      'Clearing application settings',
      metadata: {'settingsId': _settingsId},
    );

    try {
      final db = await database.database;

      final deletedRows = await db.delete(
        'settings',
        where: 'id = ?',
        whereArgs: [_settingsId],
      );

      logger.info(
        'Settings cleared',
        metadata: {'settingsId': _settingsId, 'deletedRows': deletedRows},
      );
    } catch (error, stackTrace) {
      logger.error(
        'Failed to clear settings',
        metadata: {
          'settingsId': _settingsId,
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );

      rethrow;
    }
  }

  Map<String, dynamic> _toRow(SettingsModel settings) {
    logger.debug(
      'Mapping settings to database row',
      metadata: {'settingsId': _settingsId},
    );

    try {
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
    } catch (error, stackTrace) {
      logger.error(
        'Failed to map settings to database row',
        metadata: {
          'settingsId': _settingsId,
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );

      rethrow;
    }
  }

  SettingsModel _fromRow(Map<String, dynamic> row) {
    logger.debug(
      'Mapping settings database row',
      metadata: {'settingsId': _settingsId},
    );

    try {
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
    } catch (error, stackTrace) {
      logger.error(
        'Failed to map settings database row',
        metadata: {
          'settingsId': _settingsId,
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );

      rethrow;
    }
  }

  SettingsModel _defaultSettings() {
    logger.debug('Creating default settings');

    return SettingsModel(
      themeMode: ThemeModeType.system,
      llmProvider: LlmProviderType.openaiCompatible,
      llmBaseUrl: null,
      llmModel: null,
      enableMemory: true,
      enableNotifications: true,
      updatedAt: DateTime.now(),
    );
  }
}
