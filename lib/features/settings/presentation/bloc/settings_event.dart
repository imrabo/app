import '../../domain/entities/settings.dart';

sealed class SettingsEvent {
  const SettingsEvent();
}

final class LoadSettings extends SettingsEvent {
  const LoadSettings();
}

final class UpdateSettings extends SettingsEvent {
  final Settings settings;

  const UpdateSettings(this.settings);
}

final class UpdateLlmSettings extends SettingsEvent {
  final Settings settings;

  const UpdateLlmSettings(this.settings);
}

final class ClearSettingsError extends SettingsEvent {
  const ClearSettingsError();
}
