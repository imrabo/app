import 'package:imrabo/core/logging/logger.dart';
import 'package:imrabo/features/settings/data/enums/llm_provider_type_enum.dart';
import 'package:imrabo/features/settings/data/enums/theme_mode_enum.dart';
import 'package:sqflite/sqflite.dart';

import '../../../../core/storage/database.dart';
import '../models/settings_model.dart';

class SettingsLocalDataSource {
  static const String _settingsId = '1';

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

      final settings = SettingsModel.fromDatabase(rows.first);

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
        settings.toDatabase(),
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
        settings.toDatabase()..remove('id'),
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
