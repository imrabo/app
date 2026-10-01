import '../../domain/entities/connection.dart';
import '../../domain/repositories/connections_repository.dart';
import '../datasources/connections_local_data_source.dart';
import '../datasources/connections_remote_data_source.dart';
import '../models/connection_model.dart';

class ConnectionsRepositoryImpl implements ConnectionsRepository {
  final ConnectionsLocalDataSource localDataSource;
  final ConnectionsRemoteDataSource remoteDataSource;

  ConnectionsRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
  });

  @override
  Future<List<Connection>> getConnections() {
    return localDataSource.getConnections();
  }

  @override
  Future<Connection?> getConnection(String connectionId) {
    return localDataSource.getConnection(connectionId);
  }

  @override
  Future<void> createConnection(Connection connection) {
    return localDataSource.saveConnection(
      ConnectionModel.fromEntity(connection),
    );
  }

  @override
  Future<void> updateConnection(Connection connection) {
    return localDataSource.saveConnection(
      ConnectionModel.fromEntity(connection),
    );
  }

  @override
  Future<void> deleteConnection(String connectionId) {
    return localDataSource.deleteConnection(connectionId);
  }

  // @override
  // Future<bool> testConnection(
  //   Connection connection,
  // ) {
  //   return remoteDataSource.testConnection(
  //     ConnectionModel.fromEntity(connection),
  //   );
  // }
}
