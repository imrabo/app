import '../../domain/entities/settings.dart';
import '../../domain/repositories/settings_repository.dart';
import '../datasources/settings_local_data_source.dart';
import '../models/settings_model.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  final SettingsLocalDataSource localDataSource;

  SettingsRepositoryImpl({required this.localDataSource});

  @override
  Future<Settings> getSettings() {
    return localDataSource.getSettings();
  }

  @override
  Future<void> updateSettings(Settings settings) {
    return localDataSource.updateSettings(SettingsModel.fromEntity(settings));
  }

  @override
  Future<Settings> getLlmSettings() {
    return localDataSource.getSettings();
  }

  @override
  Future<void> updateLlmSettings(Settings settings) {
    return localDataSource.updateSettings(SettingsModel.fromEntity(settings));
  }
}
