import '../../domain/entities/memory.dart';

enum MemoryStatus {
  initial,
  loading,
  loaded,
  searching,
  creating,
  updating,
  deleting,
  failure,
}

class MemoryState {
  final MemoryStatus status;
  final List<Memory> memories;
  final String searchQuery;
  final String? errorMessage;

  const MemoryState({
    this.status = MemoryStatus.initial,
    this.memories = const [],
    this.searchQuery = '',
    this.errorMessage,
  });

  MemoryState copyWith({
    MemoryStatus? status,
    List<Memory>? memories,
    String? searchQuery,
    String? errorMessage,
    bool clearError = false,
  }) {
    return MemoryState(
      status: status ?? this.status,
      memories: memories ?? this.memories,
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage: clearError
          ? null
          : errorMessage ?? this.errorMessage,
    );
  }
}