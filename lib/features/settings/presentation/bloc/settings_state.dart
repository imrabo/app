import '../../domain/entities/settings.dart';

enum SettingsStatus {
  initial,
  loading,
  loaded,
  updating,
  updatingLlm,
  failure,
}

class SettingsState {
  final SettingsStatus status;
  final Settings? settings;
  final String? errorMessage;

  const SettingsState({
    this.status = SettingsStatus.initial,
    this.settings,
    this.errorMessage,
  });

  SettingsState copyWith({
    SettingsStatus? status,
    Settings? settings,
    String? errorMessage,
    bool clearError = false,
  }) {
    return SettingsState(
      status: status ?? this.status,
      settings: settings ?? this.settings,
      errorMessage: clearError
          ? null
          : errorMessage ?? this.errorMessage,
    );
  }
}