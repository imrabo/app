import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/connections_bloc.dart';
import '../bloc/connections_event.dart';
import '../bloc/connections_state.dart';

class ConnectionsView extends StatefulWidget {
  const ConnectionsView({super.key});

  @override
  State<ConnectionsView> createState() => _ConnectionsViewState();
}

class _ConnectionsViewState extends State<ConnectionsView> {
  @override
  void initState() {
    super.initState();

    context.read<ConnectionsBloc>().add(const LoadConnections());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Connections'),
        actions: [
          IconButton(
            onPressed: () {
              context.read<ConnectionsBloc>().add(const LoadConnections());
            },
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            onPressed: () {
              // Connection creation UI will be added
              // when the connection form is defined.
            },
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: BlocBuilder<ConnectionsBloc, ConnectionsState>(
        builder: (context, state) {
          if (state.status == ConnectionsStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.status == ConnectionsStatus.failure &&
              state.connections.isEmpty) {
            return Center(
              child: Text(state.errorMessage ?? 'Failed to load connections.'),
            );
          }

          if (state.connections.isEmpty) {
            return const Center(child: Text('No connections configured.'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: state.connections.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final connection = state.connections[index];

              final isTesting =
                  state.testingConnectionId == connection.id &&
                  state.status == ConnectionsStatus.testing;

              return Card(
                child: ListTile(
                  leading: const Icon(Icons.link),
                  title: Text(connection.name),
                  subtitle: Text(connection.type),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _ConnectionStatus(status: connection.status.name),
                      const SizedBox(width: 8),
                      isTesting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : IconButton(
                              onPressed: () {
                                context.read<ConnectionsBloc>().add(
                                  TestConnection(connection),
                                );
                              },
                              icon: const Icon(Icons.sync),
                            ),
                      IconButton(
                        onPressed: () {
                          context.read<ConnectionsBloc>().add(
                            DeleteConnection(connection.id),
                          );
                        },
                        icon: const Icon(Icons.delete_outline),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _ConnectionStatus extends StatelessWidget {
  final String status;

  const _ConnectionStatus({required this.status});

  @override
  Widget build(BuildContext context) {
    return Chip(label: Text(status), visualDensity: VisualDensity.compact);
  }
}
