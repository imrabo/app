import '../../domain/entities/connection.dart';

sealed class ConnectionsEvent {
  const ConnectionsEvent();
}

final class LoadConnections extends ConnectionsEvent {
  const LoadConnections();
}

final class CreateConnection extends ConnectionsEvent {
  final Connection connection;

  const CreateConnection(this.connection);
}

final class UpdateConnection extends ConnectionsEvent {
  final Connection connection;

  const UpdateConnection(this.connection);
}

final class DeleteConnection extends ConnectionsEvent {
  final String connectionId;

  const DeleteConnection(this.connectionId);
}

final class TestConnection extends ConnectionsEvent {
  final Connection connection;

  const TestConnection(this.connection);
}

final class ClearConnectionsError extends ConnectionsEvent {
  const ClearConnectionsError();
}