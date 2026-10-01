import '../entities/connection.dart';

abstract class ConnectionsRepository {
  Future<List<Connection>> getConnections();

  Future<Connection?> getConnection(String connectionId);

  Future<void> createConnection(Connection connection);

  Future<void> updateConnection(Connection connection);

  Future<void> deleteConnection(String connectionId);

  // Future<bool> testConnection(
  //   Connection connection,
  // );
}
