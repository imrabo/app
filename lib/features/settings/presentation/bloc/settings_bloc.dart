import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/settings_repository.dart';
import 'settings_event.dart';
import 'settings_state.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final SettingsRepository repository;

  SettingsBloc({
    required this.repository,
  }) : super(const SettingsState()) {
    on<LoadSettings>(_onLoadSettings);
    on<UpdateSettings>(_onUpdateSettings);
    on<UpdateLlmSettings>(_onUpdateLlmSettings);
    on<ClearSettingsError>(_onClearError);
  }

  Future<void> _onLoadSettings(
    LoadSettings event,
    Emitter<SettingsState> emit,
  ) async {
    emit(state.copyWith(
      status: SettingsStatus.loading,
      clearError: true,
    ));

    try {
      final settings = await repository.getSettings();

      emit(state.copyWith(
        status: SettingsStatus.loaded,
        settings: settings,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: SettingsStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onUpdateSettings(
    UpdateSettings event,
    Emitter<SettingsState> emit,
  ) async {
    emit(state.copyWith(
      status: SettingsStatus.updating,
      clearError: true,
    ));

    try {
      await repository.updateSettings(event.settings);

      emit(state.copyWith(
        status: SettingsStatus.loaded,
        settings: event.settings,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: SettingsStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onUpdateLlmSettings(
    UpdateLlmSettings event,
    Emitter<SettingsState> emit,
  ) async {
    emit(state.copyWith(
      status: SettingsStatus.updatingLlm,
      clearError: true,
    ));

    try {
      await repository.updateLlmSettings(event.settings);

      emit(state.copyWith(
        status: SettingsStatus.loaded,
        settings: event.settings,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: SettingsStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  void _onClearError(
    ClearSettingsError event,
    Emitter<SettingsState> emit,
  ) {
    emit(state.copyWith(
      clearError: true,
    ));
  }
}