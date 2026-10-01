import '../entities/memory.dart';

abstract class MemoryRepository {
  Future<List<Memory>> getMemories();

  Future<Memory?> getMemory(
    String memoryId,
  );

  Future<List<Memory>> searchMemories(
    String query,
  );

  Future<void> createMemory(
    Memory memory,
  );

  Future<void> updateMemory(
    Memory memory,
  );

  Future<void> deleteMemory(
    String memoryId,
  );
}