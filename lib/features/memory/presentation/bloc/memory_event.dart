import '../../domain/entities/memory.dart';

sealed class MemoryEvent {
  const MemoryEvent();
}

final class LoadMemories extends MemoryEvent {
  const LoadMemories();
}

final class SearchMemories extends MemoryEvent {
  final String query;

  const SearchMemories(this.query);
}

final class CreateMemory extends MemoryEvent {
  final Memory memory;

  const CreateMemory(this.memory);
}

final class UpdateMemory extends MemoryEvent {
  final Memory memory;

  const UpdateMemory(this.memory);
}

final class DeleteMemory extends MemoryEvent {
  final String memoryId;

  const DeleteMemory(this.memoryId);
}

final class ClearMemoryError extends MemoryEvent {
  const ClearMemoryError();
}
