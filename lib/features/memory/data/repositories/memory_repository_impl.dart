import '../../domain/entities/memory.dart';
import '../../domain/repositories/memory_repository.dart';
import '../datasources/memory_local_data_source.dart';
import '../models/memory_model.dart';

class MemoryRepositoryImpl implements MemoryRepository {
  final MemoryLocalDataSource localDataSource;

  MemoryRepositoryImpl({
    required this.localDataSource,
  });

  @override
  Future<List<Memory>> getMemories() {
    return localDataSource.getMemories();
  }

  @override
  Future<Memory?> getMemory(
    String memoryId,
  ) {
    return localDataSource.getMemory(
      memoryId,
    );
  }

  @override
  Future<List<Memory>> searchMemories(
    String query,
  ) {
    return localDataSource.searchMemories(
      query,
    );
  }

  @override
  Future<void> createMemory(
    Memory memory,
  ) {
    return localDataSource.saveMemory(
      MemoryModel.fromEntity(memory),
    );
  }

  @override
  Future<void> updateMemory(
    Memory memory,
  ) {
    return localDataSource.updateMemory(
      MemoryModel.fromEntity(memory),
    );
  }

  @override
  Future<void> deleteMemory(
    String memoryId,
  ) {
    return localDataSource.deleteMemory(
      memoryId,
    );
  }
}