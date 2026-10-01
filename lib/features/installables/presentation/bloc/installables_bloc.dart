import 'package:flutter_bloc/flutter_bloc.dart';

// import '../../domain/entities/installable.dart';
import '../../domain/repositories/installables_repository.dart';
import 'installables_event.dart';
import 'installables_state.dart';

class InstallablesBloc extends Bloc<InstallablesEvent, InstallablesState> {
  final InstallablesRepository repository;

  InstallablesBloc({required this.repository})
    : super(const InstallablesState()) {
    on<LoadInstallables>(_onLoadInstallables);
    on<InstallInstallable>(_onInstall);
    on<UninstallInstallable>(_onUninstall);
    on<EnableInstallable>(_onEnable);
    on<DisableInstallable>(_onDisable);
    // on<ValidateInstallable>(_onValidate);
    on<ClearInstallablesError>(_onClearError);
  }

  Future<void> _onLoadInstallables(
    LoadInstallables event,
    Emitter<InstallablesState> emit,
  ) async {
    emit(state.copyWith(status: InstallablesStatus.loading, clearError: true));

    try {
      final installables = await repository.getInstallables();

      emit(
        state.copyWith(
          status: InstallablesStatus.loaded,
          installables: installables,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: InstallablesStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onInstall(
    InstallInstallable event,
    Emitter<InstallablesState> emit,
  ) async {
    emit(
      state.copyWith(
        status: InstallablesStatus.installing,
        activeInstallableId: event.installable.id,
        clearError: true,
      ),
    );

    try {
      await repository.install(event.installable);

      final installables = await repository.getInstallables();

      emit(
        state.copyWith(
          status: InstallablesStatus.loaded,
          installables: installables,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: InstallablesStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onUninstall(
    UninstallInstallable event,
    Emitter<InstallablesState> emit,
  ) async {
    emit(
      state.copyWith(
        status: InstallablesStatus.uninstalling,
        activeInstallableId: event.installableId,
        clearError: true,
      ),
    );

    try {
      await repository.uninstall(event.installableId);

      emit(
        state.copyWith(
          status: InstallablesStatus.loaded,
          installables: state.installables
              .where((installable) => installable.id != event.installableId)
              .toList(),
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: InstallablesStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onEnable(
    EnableInstallable event,
    Emitter<InstallablesState> emit,
  ) async {
    emit(
      state.copyWith(
        status: InstallablesStatus.enabling,
        activeInstallableId: event.installable.id,
        clearError: true,
      ),
    );

    try {
      await repository.enable(event.installable);

      final installables = await repository.getInstallables();

      emit(
        state.copyWith(
          status: InstallablesStatus.loaded,
          installables: installables,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: InstallablesStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onDisable(
    DisableInstallable event,
    Emitter<InstallablesState> emit,
  ) async {
    emit(
      state.copyWith(
        status: InstallablesStatus.disabling,
        activeInstallableId: event.installable.id,
        clearError: true,
      ),
    );

    try {
      await repository.disable(event.installable);

      final installables = await repository.getInstallables();

      emit(
        state.copyWith(
          status: InstallablesStatus.loaded,
          installables: installables,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: InstallablesStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  // Future<void> _onValidate(
  //   ValidateInstallable event,
  //   Emitter<InstallablesState> emit,
  // ) async {
  //   emit(state.copyWith(
  //     status: InstallablesStatus.validating,
  //     activeInstallableId: event.installable.id,
  //     clearValidationResult: true,
  //     clearError: true,
  //   ));

  //   try {
  //     final result = await repository.validate(
  //       event.installable,
  //     );

  //     emit(state.copyWith(
  //       status: InstallablesStatus.loaded,
  //       validationResult: result,
  //     ));
  //   } catch (e) {
  //     emit(state.copyWith(
  //       status: InstallablesStatus.failure,
  //       errorMessage: e.toString(),
  //     ));
  //   }
  // }

  void _onClearError(
    ClearInstallablesError event,
    Emitter<InstallablesState> emit,
  ) {
    emit(state.copyWith(clearError: true));
  }
}
