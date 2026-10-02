import 'package:imrabo/features/memory/domain/entities/memory.dart';
import 'package:imrabo/features/memory/domain/repositories/memory_repository.dart';

class MemoryCapability {
  final MemoryRepository repository;
  const MemoryCapability({required this.repository});

  Future<List<Memory>> list() => repository.getMemories();
  Future<Memory?> get(String id) => repository.getMemory(id);
  Future<List<Memory>> search(String query) => repository.searchMemories(query);
  Future<void> create(Memory memory) => repository.createMemory(memory);
  Future<void> update(Memory memory) => repository.updateMemory(memory);
  Future<void> delete(String id) => repository.deleteMemory(id);
}
