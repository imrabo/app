import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/memory_repository.dart';
import 'memory_event.dart';
import 'memory_state.dart';

class MemoryBloc extends Bloc<MemoryEvent, MemoryState> {
  final MemoryRepository repository;

  MemoryBloc({required this.repository}) : super(const MemoryState()) {
    on<LoadMemories>(_onLoadMemories);
    on<SearchMemories>(_onSearchMemories);
    on<CreateMemory>(_onCreateMemory);
    on<UpdateMemory>(_onUpdateMemory);
    on<DeleteMemory>(_onDeleteMemory);
    on<ClearMemoryError>(_onClearError);
  }

  Future<void> _onLoadMemories(
    LoadMemories event,
    Emitter<MemoryState> emit,
  ) async {
    emit(state.copyWith(status: MemoryStatus.loading, clearError: true));

    try {
      final memories = await repository.getMemories();

      emit(
        state.copyWith(
          status: MemoryStatus.loaded,
          memories: memories,
          searchQuery: '',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: MemoryStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onSearchMemories(
    SearchMemories event,
    Emitter<MemoryState> emit,
  ) async {
    final query = event.query.trim();

    if (query.isEmpty) {
      add(const LoadMemories());
      return;
    }

    emit(
      state.copyWith(
        status: MemoryStatus.searching,
        searchQuery: query,
        clearError: true,
      ),
    );

    try {
      final memories = await repository.searchMemories(query);

      emit(state.copyWith(status: MemoryStatus.loaded, memories: memories));
    } catch (e) {
      emit(
        state.copyWith(
          status: MemoryStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onCreateMemory(
    CreateMemory event,
    Emitter<MemoryState> emit,
  ) async {
    emit(state.copyWith(status: MemoryStatus.creating, clearError: true));

    try {
      await repository.createMemory(event.memory);

      final memories = await repository.getMemories();

      emit(state.copyWith(status: MemoryStatus.loaded, memories: memories));
    } catch (e) {
      emit(
        state.copyWith(
          status: MemoryStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onUpdateMemory(
    UpdateMemory event,
    Emitter<MemoryState> emit,
  ) async {
    emit(state.copyWith(status: MemoryStatus.updating, clearError: true));

    try {
      await repository.updateMemory(event.memory);

      final memories = await repository.getMemories();

      emit(state.copyWith(status: MemoryStatus.loaded, memories: memories));
    } catch (e) {
      emit(
        state.copyWith(
          status: MemoryStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onDeleteMemory(
    DeleteMemory event,
    Emitter<MemoryState> emit,
  ) async {
    emit(state.copyWith(status: MemoryStatus.deleting, clearError: true));

    try {
      await repository.deleteMemory(event.memoryId);

      emit(
        state.copyWith(
          status: MemoryStatus.loaded,
          memories: state.memories
              .where((memory) => memory.id != event.memoryId)
              .toList(),
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: MemoryStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  void _onClearError(ClearMemoryError event, Emitter<MemoryState> emit) {
    emit(state.copyWith(clearError: true));
  }
}
