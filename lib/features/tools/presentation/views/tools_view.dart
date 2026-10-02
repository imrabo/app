import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:imrabo/features/mcp/data/models/mcp_tool.dart';
import 'package:imrabo/features/tools/config/tool.dart';
import 'package:imrabo/features/tools/presentation/bloc/tools_bloc.dart';
import 'package:imrabo/features/tools/presentation/bloc/tools_event.dart';
import 'package:imrabo/features/tools/presentation/bloc/tools_state.dart';

class ToolsView extends StatelessWidget {
  const ToolsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tools'),
        centerTitle: true,
        actions: [
          BlocBuilder<ToolsBloc, ToolsState>(
            buildWhen: (previous, current) => previous.status != current.status,
            builder: (context, state) {
              return IconButton(
                tooltip: 'Refresh tools',
                onPressed: state.status == ToolsStatus.refreshing
                    ? null
                    : () {
                        context.read<ToolsBloc>().add(const ToolsRefreshed());
                      },
                icon: state.status == ToolsStatus.refreshing
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.refresh),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<ToolsBloc, ToolsState>(
        builder: (context, state) {
          if (state.status == ToolsStatus.initial ||
              state.status == ToolsStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          return RefreshIndicator(
            onRefresh: () async {
              context.read<ToolsBloc>().add(const ToolsRefreshed());
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _BuiltinToolsSection(tools: state.builtinTools),
                const SizedBox(height: 24),
                _McpToolsSection(servers: state.mcpServers),
                if (state.error != null) ...[
                  const SizedBox(height: 16),
                  _ErrorCard(message: state.error!),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _BuiltinToolsSection extends StatelessWidget {
  final List<Tool> tools;

  const _BuiltinToolsSection({required this.tools});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Built-in tools', style: theme.textTheme.titleLarge),
        const SizedBox(height: 8),
        if (tools.isEmpty)
          const Card(
            child: ListTile(
              leading: Icon(Icons.build_outlined),
              title: Text('No built-in tools are registered.'),
            ),
          )
        else
          ...tools.map((tool) => _BuiltinToolTile(tool: tool)),
      ],
    );
  }
}

class _BuiltinToolTile extends StatelessWidget {
  final Tool tool;

  const _BuiltinToolTile({required this.tool});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.build_outlined),
        title: Text(tool.name),
        subtitle: Text(tool.description),
        trailing: const Chip(label: Text('Built-in')),
      ),
    );
  }
}

class _McpToolsSection extends StatelessWidget {
  final List<McpServerToolsState> servers;

  const _McpToolsSection({required this.servers});

  @override
  Widget build(BuildContext context) {
    final enabledServerCount = servers.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('MCP tools', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Card(
          child: ListTile(
            leading: const Icon(Icons.hub_outlined),
            title: Text('$enabledServerCount enabled servers'),
            subtitle: const Text(
              'Enabled remote MCP servers and discovered tools.',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.of(context).pushNamed('/mcp-servers');
            },
          ),
        ),
        const SizedBox(height: 8),
        if (servers.isEmpty)
          const Card(
            child: ListTile(
              leading: Icon(Icons.info_outline),
              title: Text('No enabled MCP servers.'),
              subtitle: Text('Add or enable a server to discover its tools.'),
            ),
          )
        else
          ...servers.map((server) => _McpServerToolCard(server: server)),
      ],
    );
  }
}

class _McpServerToolCard extends StatelessWidget {
  final McpServerToolsState server;

  const _McpServerToolCard({required this.server});

  @override
  Widget build(BuildContext context) {
    final hasError = server.error != null;

    return Card(
      child: ExpansionTile(
        leading: Icon(
          hasError ? Icons.error_outline : Icons.hub_outlined,
          color: hasError ? Theme.of(context).colorScheme.error : null,
        ),
        title: Text(server.server.name),
        subtitle: Text(
          hasError ? server.error! : '${server.tools.length} tools discovered',
        ),
        children: [
          if (hasError)
            ListTile(
              leading: Icon(
                Icons.error_outline,
                color: Theme.of(context).colorScheme.error,
              ),
              title: const Text('Unable to discover tools'),
              subtitle: Text(server.error!),
            )
          else if (server.tools.isEmpty)
            const ListTile(
              leading: Icon(Icons.build_circle_outlined),
              title: Text('No tools discovered.'),
            )
          else
            ...server.tools.map((tool) => _McpToolTile(tool: tool)),
        ],
      ),
    );
  }
}

class _McpToolTile extends StatelessWidget {
  final McpTool tool;

  const _McpToolTile({required this.tool});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      contentPadding: const EdgeInsets.only(left: 72, right: 16),
      leading: const Icon(Icons.build_circle_outlined),
      title: Text(tool.name),
      subtitle: Text(tool.description),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  final String message;

  const _ErrorCard({required this.message});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(
          Icons.error_outline,
          color: Theme.of(context).colorScheme.error,
        ),
        title: const Text('Unable to load tools'),
        subtitle: Text(message),
      ),
    );
  }
}
