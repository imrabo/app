import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/connection.dart';
import '../../domain/repositories/connections_repository.dart';
import 'connections_event.dart';
import 'connections_state.dart';

class ConnectionsBloc extends Bloc<ConnectionsEvent, ConnectionsState> {
  final ConnectionsRepository repository;

  ConnectionsBloc({required this.repository})
    : super(const ConnectionsState()) {
    on<LoadConnections>(_onLoadConnections);
    on<CreateConnection>(_onCreateConnection);
    on<UpdateConnection>(_onUpdateConnection);
    on<DeleteConnection>(_onDeleteConnection);
    // on<TestConnection>(_onTestConnection);
    on<ClearConnectionsError>(_onClearError);
  }

  Future<void> _onLoadConnections(
    LoadConnections event,
    Emitter<ConnectionsState> emit,
  ) async {
    emit(state.copyWith(status: ConnectionsStatus.loading, clearError: true));

    try {
      final connections = await repository.getConnections();

      emit(
        state.copyWith(
          status: ConnectionsStatus.loaded,
          connections: connections,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: ConnectionsStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onCreateConnection(
    CreateConnection event,
    Emitter<ConnectionsState> emit,
  ) async {
    emit(state.copyWith(status: ConnectionsStatus.creating, clearError: true));

    try {
      await repository.createConnection(event.connection);

      final connections = await repository.getConnections();

      emit(
        state.copyWith(
          status: ConnectionsStatus.loaded,
          connections: connections,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: ConnectionsStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onUpdateConnection(
    UpdateConnection event,
    Emitter<ConnectionsState> emit,
  ) async {
    emit(state.copyWith(status: ConnectionsStatus.updating, clearError: true));

    try {
      await repository.updateConnection(event.connection);

      final connections = await repository.getConnections();

      emit(
        state.copyWith(
          status: ConnectionsStatus.loaded,
          connections: connections,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: ConnectionsStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onDeleteConnection(
    DeleteConnection event,
    Emitter<ConnectionsState> emit,
  ) async {
    emit(state.copyWith(status: ConnectionsStatus.deleting, clearError: true));

    try {
      await repository.deleteConnection(event.connectionId);

      emit(
        state.copyWith(
          status: ConnectionsStatus.loaded,
          connections: state.connections
              .where((connection) => connection.id != event.connectionId)
              .toList(),
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: ConnectionsStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  // Future<void> _onTestConnection(
  //   TestConnection event,
  //   Emitter<ConnectionsState> emit,
  // ) async {
  //   emit(state.copyWith(
  //     status: ConnectionsStatus.testing,
  //     testingConnectionId: event.connection.id,
  //     clearTestResult: true,
  //     clearError: true,
  //   ));

  //   try {
  //     final result = await repository.testConnection(
  //       event.connection,
  //     );

  //     emit(state.copyWith(
  //       status: ConnectionsStatus.loaded,
  //       testResult: result,
  //     ));
  //   } catch (e) {
  //     emit(state.copyWith(
  //       status: ConnectionsStatus.failure,
  //       errorMessage: e.toString(),
  //     ));
  //   }
  // }

  void _onClearError(
    ClearConnectionsError event,
    Emitter<ConnectionsState> emit,
  ) {
    emit(state.copyWith(clearError: true));
  }
}
