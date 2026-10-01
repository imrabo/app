import 'package:imrabo/core/logging/logger.dart';

import '../../domain/entities/settings.dart';
import '../../domain/repositories/settings_repository.dart';
import '../datasources/settings_local_data_source.dart';
import '../models/settings_model.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  final SettingsLocalDataSource localDataSource;

  SettingsRepositoryImpl({required this.localDataSource});

  @override
  Future<Settings> getSettings() async {
    logger.debug('Repository: loading settings');

    try {
      final settings = await localDataSource.getSettings();

      logger.info(
        'Repository: settings loaded',
        metadata: {
          'llmProvider': settings.llmProvider.name,
          'llmModel': settings.llmModel,
          'themeMode': settings.themeMode.name,
          'enableMemory': settings.enableMemory,
          'enableNotifications': settings.enableNotifications,
        },
      );

      return settings.toEntity();
    } catch (error, stackTrace) {
      logger.error(
        'Repository: failed to load settings',
        metadata: {
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );

      rethrow;
    }
  }

  @override
  Future<void> updateSettings(Settings settings) async {
    logger.debug(
      'Repository: updating settings',
      metadata: {
        'llmProvider': settings.llmProvider.name,
        'llmModel': settings.llmModel,
        'themeMode': settings.themeMode.name,
        'enableMemory': settings.enableMemory,
        'enableNotifications': settings.enableNotifications,
      },
    );

    try {
      await localDataSource.updateSettings(SettingsModel.fromEntity(settings));

      logger.info(
        'Repository: settings updated',
        metadata: {
          'llmProvider': settings.llmProvider.name,
          'llmModel': settings.llmModel,
        },
      );
    } catch (error, stackTrace) {
      logger.error(
        'Repository: failed to update settings',
        metadata: {
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );

      rethrow;
    }
  }

  @override
  Future<Settings> getLlmSettings() async {
    logger.debug('Repository: loading LLM settings');

    try {
      final settings = await localDataSource.getSettings();

      logger.info(
        'Repository: LLM settings loaded',
        metadata: {
          'llmProvider': settings.llmProvider.name,
          'llmModel': settings.llmModel,
          'llmBaseUrl': settings.llmBaseUrl,
        },
      );

      return settings.toEntity();
    } catch (error, stackTrace) {
      logger.error(
        'Repository: failed to load LLM settings',
        metadata: {
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );

      rethrow;
    }
  }

  @override
  Future<void> updateLlmSettings(Settings settings) async {
    logger.debug(
      'Repository: updating LLM settings',
      metadata: {
        'llmProvider': settings.llmProvider.name,
        'llmModel': settings.llmModel,
        'llmBaseUrl': settings.llmBaseUrl,
      },
    );

    try {
      await localDataSource.updateSettings(SettingsModel.fromEntity(settings));

      logger.info(
        'Repository: LLM settings updated',
        metadata: {
          'llmProvider': settings.llmProvider.name,
          'llmModel': settings.llmModel,
          'llmBaseUrl': settings.llmBaseUrl,
        },
      );
    } catch (error, stackTrace) {
      logger.error(
        'Repository: failed to update LLM settings',
        metadata: {
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );

      rethrow;
    }
  }
}
