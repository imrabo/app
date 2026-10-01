import '../../domain/entities/installable.dart';

enum InstallablesStatus {
  initial,
  loading,
  loaded,
  installing,
  uninstalling,
  enabling,
  disabling,
  validating,
  failure,
}

class InstallablesState {
  final InstallablesStatus status;
  final List<Installable> installables;
  final String? activeInstallableId;
  final bool? validationResult;
  final String? errorMessage;

  const InstallablesState({
    this.status = InstallablesStatus.initial,
    this.installables = const [],
    this.activeInstallableId,
    this.validationResult,
    this.errorMessage,
  });

  InstallablesState copyWith({
    InstallablesStatus? status,
    List<Installable>? installables,
    String? activeInstallableId,
    bool? validationResult,
    String? errorMessage,
    bool clearValidationResult = false,
    bool clearError = false,
  }) {
    return InstallablesState(
      status: status ?? this.status,
      installables: installables ?? this.installables,
      activeInstallableId:
          activeInstallableId ?? this.activeInstallableId,
      validationResult: clearValidationResult
          ? null
          : validationResult ?? this.validationResult,
      errorMessage: clearError
          ? null
          : errorMessage ?? this.errorMessage,
    );
  }
}