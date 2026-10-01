import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/connection.dart';
import '../bloc/connections_bloc.dart';
import '../bloc/connections_event.dart';
import '../bloc/connections_state.dart';

class ConnectionDetailView extends StatelessWidget {
  final Connection connection;

  const ConnectionDetailView({super.key, required this.connection});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(connection.name)),
      body: BlocBuilder<ConnectionsBloc, ConnectionsState>(
        builder: (context, state) {
          final isTesting =
              state.testingConnectionId == connection.id &&
              state.status == ConnectionsStatus.testing;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Name
              ListTile(
                leading: const Icon(Icons.link),
                title: const Text('Name'),
                subtitle: Text(connection.name),
              ),

              // Type
              ListTile(
                leading: const Icon(Icons.category_outlined),
                title: const Text('Type'),
                subtitle: Text(connection.type),
              ),

              // Status
              ListTile(
                leading: const Icon(Icons.circle_outlined),
                title: const Text('Status'),
                subtitle: Text(connection.status.name),
              ),

              // Endpoint
              if (connection.config.endpoint != null)
                ListTile(
                  leading: const Icon(Icons.language),
                  title: const Text('Endpoint'),
                  subtitle: Text(connection.config.endpoint!),
                ),

              // Test
              ListTile(
                leading: const Icon(Icons.sync),
                title: const Text('Test connection'),
                trailing: isTesting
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
                        icon: const Icon(Icons.play_arrow),
                      ),
              ),

              // Delete
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.red),
                title: const Text('Delete connection'),
                onTap: () {
                  context.read<ConnectionsBloc>().add(
                    DeleteConnection(connection.id),
                  );

                  Navigator.of(context).pop();
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
