import '../entities/installable.dart';

abstract class InstallablesRepository {
  Future<List<Installable>> getInstallables();

  Future<Installable?> getInstallable(String installableId);

  Future<void> install(Installable installable);

  Future<void> uninstall(String installableId);

  Future<void> enable(Installable installable);

  Future<void> disable(Installable installable);

  // Future<bool> validate(
  //   Installable installable,
  // );
}
