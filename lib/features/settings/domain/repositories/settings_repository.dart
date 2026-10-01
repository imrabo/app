import '../entities/settings.dart';

abstract class SettingsRepository {
  Future<Settings> getSettings();

  Future<void> updateSettings(
    Settings settings,
  );

  Future<Settings> getLlmSettings();

  Future<void> updateLlmSettings(
    Settings settings,
  );
}