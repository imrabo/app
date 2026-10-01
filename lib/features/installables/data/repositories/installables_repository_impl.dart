import '../../domain/entities/installable.dart';
import '../../domain/repositories/installables_repository.dart';
import '../datasources/installables_local_data_source.dart';
import '../datasources/installables_remote_data_source.dart';
import '../models/installable_model.dart';
import '../models/installable_manifest_model.dart';

class InstallablesRepositoryImpl implements InstallablesRepository {
  final InstallablesLocalDataSource localDataSource;
  final InstallablesRemoteDataSource remoteDataSource;

  InstallablesRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
  });

  @override
  Future<List<Installable>> getInstallables() {
    return localDataSource.getInstallables();
  }

  @override
  Future<Installable?> getInstallable(String installableId) {
    return localDataSource.getInstallable(installableId);
  }

  @override
  Future<void> install(Installable installable) {
    return localDataSource.saveInstallable(
      InstallableModel.fromEntity(installable),
    );
  }

  @override
  Future<void> uninstall(String installableId) {
    return localDataSource.deleteInstallable(installableId);
  }

  @override
  Future<void> enable(Installable installable) {
    return localDataSource.updateInstallable(
      InstallableModel.fromEntity(installable),
    );
  }

  @override
  Future<void> disable(Installable installable) {
    return localDataSource.updateInstallable(
      InstallableModel.fromEntity(installable),
    );
  }

  // @override
  // Future<bool> validate(
  //   Installable installable,
  // ) async {
  //   final manifest = InstallableManifestModel.fromEntity(
  //     installable.manifest,
  //   );

  //   return remoteDataSource.validateInstallable(
  //     manifest,
  //   );
  // }
}
