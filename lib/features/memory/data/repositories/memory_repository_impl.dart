import 'package:imrabo/core/logging/logger.dart';

import '../../domain/entities/memory.dart';
import '../../domain/repositories/memory_repository.dart';
import '../datasources/memory_local_data_source.dart';
import '../models/memory_model.dart';

class MemoryRepositoryImpl implements MemoryRepository {
  final MemoryLocalDataSource localDataSource;

  MemoryRepositoryImpl({required this.localDataSource});

  @override
  Future<List<Memory>> getMemories() async {
    logger.debug('Repository: loading memories');

    try {
      final memories = await localDataSource.getMemories();

      logger.info(
        'Repository: memories loaded',
        metadata: {'count': memories.length},
      );

      return memories;
    } catch (error, stackTrace) {
      logger.error(
        'Repository: failed to load memories',
        metadata: {
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );

      rethrow;
    }
  }

  @override
  Future<Memory?> getMemory(String memoryId) async {
    logger.debug(
      'Repository: loading memory',
      metadata: {'memoryId': memoryId},
    );

    try {
      final memory = await localDataSource.getMemory(memoryId);

      if (memory == null) {
        logger.warning(
          'Repository: memory not found',
          metadata: {'memoryId': memoryId},
        );

        return null;
      }

      logger.info(
        'Repository: memory loaded',
        metadata: {'memoryId': memoryId},
      );

      return memory;
    } catch (error, stackTrace) {
      logger.error(
        'Repository: failed to load memory',
        metadata: {
          'memoryId': memoryId,
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );

      rethrow;
    }
  }

  @override
  Future<List<Memory>> searchMemories(String query) async {
    logger.debug('Repository: searching memories', metadata: {'query': query});

    try {
      final memories = await localDataSource.searchMemories(query);

      logger.info(
        'Repository: memory search completed',
        metadata: {'query': query, 'count': memories.length},
      );

      return memories;
    } catch (error, stackTrace) {
      logger.error(
        'Repository: failed to search memories',
        metadata: {
          'query': query,
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );

      rethrow;
    }
  }

  @override
  Future<void> createMemory(Memory memory) async {
    logger.debug(
      'Repository: creating memory',
      metadata: {
        'memoryId': memory.id,
        'type': memory.type,
        'scope': memory.scope,
      },
    );

    try {
      await localDataSource.saveMemory(MemoryModel.fromEntity(memory));

      logger.info(
        'Repository: memory created',
        metadata: {'memoryId': memory.id},
      );
    } catch (error, stackTrace) {
      logger.error(
        'Repository: failed to create memory',
        metadata: {
          'memoryId': memory.id,
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );

      rethrow;
    }
  }

  @override
  Future<void> updateMemory(Memory memory) async {
    logger.debug(
      'Repository: updating memory',
      metadata: {'memoryId': memory.id},
    );

    try {
      await localDataSource.updateMemory(MemoryModel.fromEntity(memory));

      logger.info(
        'Repository: memory updated',
        metadata: {'memoryId': memory.id},
      );
    } catch (error, stackTrace) {
      logger.error(
        'Repository: failed to update memory',
        metadata: {
          'memoryId': memory.id,
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );

      rethrow;
    }
  }

  @override
  Future<void> deleteMemory(String memoryId) async {
    logger.debug(
      'Repository: deleting memory',
      metadata: {'memoryId': memoryId},
    );

    try {
      await localDataSource.deleteMemory(memoryId);

      logger.info(
        'Repository: memory deleted',
        metadata: {'memoryId': memoryId},
      );
    } catch (error, stackTrace) {
      logger.error(
        'Repository: failed to delete memory',
        metadata: {
          'memoryId': memoryId,
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );

      rethrow;
    }
  }
}
