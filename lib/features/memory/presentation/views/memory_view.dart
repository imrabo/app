import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/memory_bloc.dart';
import '../bloc/memory_event.dart';
import '../bloc/memory_state.dart';

class MemoryView extends StatefulWidget {
  const MemoryView({super.key});

  @override
  State<MemoryView> createState() => _MemoryViewState();
}

class _MemoryViewState extends State<MemoryView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();

    context.read<MemoryBloc>().add(const LoadMemories());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _search() {
    context.read<MemoryBloc>().add(SearchMemories(_searchController.text));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Memory'),
        actions: [
          IconButton(
            onPressed: () {
              context.read<MemoryBloc>().add(const LoadMemories());
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onSubmitted: (_) => _search(),
              decoration: InputDecoration(
                hintText: 'Search memory...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  onPressed: _search,
                  icon: const Icon(Icons.arrow_forward),
                ),
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(
            child: BlocBuilder<MemoryBloc, MemoryState>(
              builder: (context, state) {
                if (state.status == MemoryStatus.loading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state.status == MemoryStatus.failure &&
                    state.memories.isEmpty) {
                  return Center(
                    child: Text(state.errorMessage ?? 'Failed to load memory.'),
                  );
                }

                if (state.memories.isEmpty) {
                  return const Center(child: Text('No memories found.'));
                }

                return ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: state.memories.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final memory = state.memories[index];

                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.memory_outlined),
                        title: Text(memory.content),
                        subtitle: Text(
                          '${memory.type.name} • '
                          '${memory.scope.name}',
                        ),
                        trailing: PopupMenuButton<String>(
                          onSelected: (value) {
                            if (value == 'delete') {
                              context.read<MemoryBloc>().add(
                                DeleteMemory(memory.id),
                              );
                            }
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(
                              value: 'delete',
                              child: Text('Delete'),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Memory creation form will be connected here.
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
