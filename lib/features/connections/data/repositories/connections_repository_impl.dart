import 'package:imrabo/core/logging/logger.dart';

import '../../domain/entities/connection.dart';
import '../../domain/repositories/connections_repository.dart';
import '../datasources/connections_local_data_source.dart';
import '../models/connection_model.dart';

class ConnectionsRepositoryImpl implements ConnectionsRepository {
  final ConnectionsLocalDataSource localDataSource;

  ConnectionsRepositoryImpl({required this.localDataSource});

  @override
  Future<List<Connection>> getConnections() async {
    logger.debug('Repository: loading connections');

    try {
      final connections = await localDataSource.getConnections();

      logger.info(
        'Repository: connections loaded',
        metadata: {'count': connections.length},
      );

      return connections;
    } catch (error, stackTrace) {
      logger.error(
        'Repository: failed to load connections',
        metadata: {
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );

      rethrow;
    }
  }

  @override
  Future<Connection?> getConnection(String connectionId) async {
    logger.debug(
      'Repository: loading connection',
      metadata: {'connectionId': connectionId},
    );

    try {
      final connection = await localDataSource.getConnection(connectionId);

      if (connection == null) {
        logger.warning(
          'Repository: connection not found',
          metadata: {'connectionId': connectionId},
        );

        return null;
      }

      logger.info(
        'Repository: connection loaded',
        metadata: {'connectionId': connectionId},
      );

      return connection;
    } catch (error, stackTrace) {
      logger.error(
        'Repository: failed to load connection',
        metadata: {
          'connectionId': connectionId,
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );

      rethrow;
    }
  }

  @override
  Future<void> createConnection(Connection connection) async {
    logger.debug(
      'Repository: creating connection',
      metadata: {
        'connectionId': connection.id,
        'name': connection.name,
        'type': connection.type,
        'status': connection.status,
      },
    );

    try {
      await localDataSource.saveConnection(
        ConnectionModel.fromEntity(connection),
      );

      logger.info(
        'Repository: connection created',
        metadata: {'connectionId': connection.id, 'name': connection.name},
      );
    } catch (error, stackTrace) {
      logger.error(
        'Repository: failed to create connection',
        metadata: {
          'connectionId': connection.id,
          'name': connection.name,
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );

      rethrow;
    }
  }

  @override
  Future<void> updateConnection(Connection connection) async {
    logger.debug(
      'Repository: updating connection',
      metadata: {
        'connectionId': connection.id,
        'name': connection.name,
        'type': connection.type,
        'status': connection.status,
      },
    );

    try {
      await localDataSource.saveConnection(
        ConnectionModel.fromEntity(connection),
      );

      logger.info(
        'Repository: connection updated',
        metadata: {'connectionId': connection.id, 'name': connection.name},
      );
    } catch (error, stackTrace) {
      logger.error(
        'Repository: failed to update connection',
        metadata: {
          'connectionId': connection.id,
          'name': connection.name,
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );

      rethrow;
    }
  }

  @override
  Future<void> deleteConnection(String connectionId) async {
    logger.debug(
      'Repository: deleting connection',
      metadata: {'connectionId': connectionId},
    );

    try {
      await localDataSource.deleteConnection(connectionId);

      logger.info(
        'Repository: connection deleted',
        metadata: {'connectionId': connectionId},
      );
    } catch (error, stackTrace) {
      logger.error(
        'Repository: failed to delete connection',
        metadata: {
          'connectionId': connectionId,
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );

      rethrow;
    }
  }
}
