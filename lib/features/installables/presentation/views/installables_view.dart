import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/installables_bloc.dart';
import '../bloc/installables_event.dart';
import '../bloc/installables_state.dart';

class InstallablesView extends StatefulWidget {
  const InstallablesView({
    super.key,
  });

  @override
  State<InstallablesView> createState() =>
      _InstallablesViewState();
}

class _InstallablesViewState
    extends State<InstallablesView> {
  @override
  void initState() {
    super.initState();

    context.read<InstallablesBloc>().add(
          const LoadInstallables(),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Installables'),
        actions: [
          IconButton(
            onPressed: () {
              context.read<InstallablesBloc>().add(
                    const LoadInstallables(),
                  );
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: BlocBuilder<InstallablesBloc, InstallablesState>(
        builder: (context, state) {
          if (state.status == InstallablesStatus.loading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (state.status == InstallablesStatus.failure &&
              state.installables.isEmpty) {
            return Center(
              child: Text(
                state.errorMessage ??
                    'Failed to load installables.',
              ),
            );
          }

          if (state.installables.isEmpty) {
            return const Center(
              child: Text('No installables installed.'),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: state.installables.length,
            separatorBuilder: (_, __) =>
                const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final installable =
                  state.installables[index];

              final isActive =
                  state.activeInstallableId ==
                      installable.id;

              return Card(
                child: ListTile(
                  leading: Icon(
                    _iconForType(
                      installable.type.name,
                    ),
                  ),
                  title: Text(installable.name),
                  subtitle: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(installable.description),
                      const SizedBox(height: 4),
                      Text(
                        'v${installable.version} • '
                        '${installable.type.name}',
                      ),
                    ],
                  ),
                  isThreeLine: true,
                  trailing: _InstallableActions(
                    installable: installable,
                    isActive: isActive,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'tool':
        return Icons.build_outlined;
      case 'mcp':
        return Icons.hub_outlined;
      case 'workflow':
        return Icons.account_tree_outlined;
      case 'skill':
        return Icons.auto_awesome_outlined;
      default:
        return Icons.extension_outlined;
    }
  }
}

class _InstallableActions extends StatelessWidget {
  final dynamic installable;
  final bool isActive;

  const _InstallableActions({
    required this.installable,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<InstallablesBloc>();

    return PopupMenuButton<String>(
      onSelected: (value) {
        switch (value) {
          case 'validate':
            bloc.add(
              ValidateInstallable(installable),
            );
            break;

          case 'enable':
            bloc.add(
              EnableInstallable(installable),
            );
            break;

          case 'disable':
            bloc.add(
              DisableInstallable(installable),
            );
            break;

          case 'uninstall':
            bloc.add(
              UninstallInstallable(
                installable.id,
              ),
            );
            break;
        }
      },
      itemBuilder: (context) {
        return [
          const PopupMenuItem(
            value: 'validate',
            child: Text('Validate'),
          ),
          const PopupMenuItem(
            value: 'enable',
            child: Text('Enable'),
          ),
          const PopupMenuItem(
            value: 'disable',
            child: Text('Disable'),
          ),
          const PopupMenuItem(
            value: 'uninstall',
            child: Text('Uninstall'),
          ),
        ];
      },
    );
  }
}