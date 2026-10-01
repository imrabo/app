import '../../domain/entities/installable.dart';

sealed class InstallablesEvent {
  const InstallablesEvent();
}

final class LoadInstallables extends InstallablesEvent {
  const LoadInstallables();
}

final class InstallInstallable extends InstallablesEvent {
  final Installable installable;

  const InstallInstallable(this.installable);
}

final class UninstallInstallable extends InstallablesEvent {
  final String installableId;

  const UninstallInstallable(this.installableId);
}

final class EnableInstallable extends InstallablesEvent {
  final Installable installable;

  const EnableInstallable(this.installable);
}

final class DisableInstallable extends InstallablesEvent {
  final Installable installable;

  const DisableInstallable(this.installable);
}

final class ValidateInstallable extends InstallablesEvent {
  final Installable installable;

  const ValidateInstallable(this.installable);
}

final class ClearInstallablesError extends InstallablesEvent {
  const ClearInstallablesError();
}