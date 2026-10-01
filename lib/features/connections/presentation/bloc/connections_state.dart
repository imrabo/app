import '../../domain/entities/connection.dart';

enum ConnectionsStatus {
  initial,
  loading,
  loaded,
  creating,
  updating,
  deleting,
  testing,
  failure,
}

class ConnectionsState {
  final ConnectionsStatus status;
  final List<Connection> connections;
  final String? testingConnectionId;
  final bool? testResult;
  final String? errorMessage;

  const ConnectionsState({
    this.status = ConnectionsStatus.initial,
    this.connections = const [],
    this.testingConnectionId,
    this.testResult,
    this.errorMessage,
  });

  ConnectionsState copyWith({
    ConnectionsStatus? status,
    List<Connection>? connections,
    String? testingConnectionId,
    bool? testResult,
    String? errorMessage,
    bool clearTestResult = false,
    bool clearError = false,
  }) {
    return ConnectionsState(
      status: status ?? this.status,
      connections: connections ?? this.connections,
      testingConnectionId:
          testingConnectionId ?? this.testingConnectionId,
      testResult: clearTestResult
          ? null
          : testResult ?? this.testResult,
      errorMessage: clearError
          ? null
          : errorMessage ?? this.errorMessage,
    );
  }
}