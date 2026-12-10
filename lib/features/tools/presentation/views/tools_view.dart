import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:imrabo/core/widgets/help_app_bar_action.dart';
import 'package:imrabo/features/mcp/data/models/mcp_tool.dart';
import 'package:imrabo/features/tools/config/api_connector_tool.dart';
import 'package:imrabo/features/tools/config/tool.dart';
import 'package:imrabo/features/tools/presentation/bloc/tools_bloc.dart';
import 'package:imrabo/features/tools/presentation/bloc/tools_event.dart';
import 'package:imrabo/features/tools/presentation/bloc/tools_state.dart';
import 'package:imrabo/routes.dart';

class ToolsView extends StatefulWidget {
  const ToolsView({super.key});
  @override
  State<ToolsView> createState() => _ToolsViewState();
}

class _ToolsViewState extends State<ToolsView> {
  String _filter = 'All';
  final _filters = const ['All', 'MCP', 'API', 'Builtin'];
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Tools'),
      actions: [
        const HelpAppBarAction(),
        IconButton(
          tooltip: 'Add tool',
          onPressed: () =>
              Navigator.of(context).pushNamed(AppRoutes.connectorCatalog),
          icon: const Icon(Icons.add_circle_outline),
        ),
        BlocBuilder<ToolsBloc, ToolsState>(
          buildWhen: (a, b) => a.status != b.status,
          builder: (context, state) => IconButton(
            tooltip: 'Refresh tools',
            onPressed: state.status == ToolsStatus.refreshing
                ? null
                : () => context.read<ToolsBloc>().add(const ToolsRefreshed()),
            icon: state.status == ToolsStatus.refreshing
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh),
          ),
        ),
      ],
    ),
    body: BlocBuilder<ToolsBloc, ToolsState>(
      builder: (context, state) {
        if (state.status == ToolsStatus.initial ||
            state.status == ToolsStatus.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        final api = state.builtinTools
            .whereType<ApiConnectorTool>()
            .cast<Tool>()
            .toList();
        final builtins = state.builtinTools
            .where((tool) => tool is! ApiConnectorTool)
            .toList();
        final mcp = state.mcpServers;
        final allCount =
            api.length +
            builtins.length +
            mcp.fold<int>(0, (n, s) => n + s.tools.length);
        final showMcp = _filter == 'All' || _filter == 'MCP';
        final showTools = _filter != 'MCP';
        return RefreshIndicator(
          onRefresh: () async {
            final completion = context.read<ToolsBloc>().stream.firstWhere(
              (s) =>
                  s.status == ToolsStatus.loaded ||
                  s.status == ToolsStatus.failure,
            );
            context.read<ToolsBloc>().add(const ToolsRefreshed());
            await completion;
          },
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '$allCount registered tools',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => Navigator.of(
                          context,
                        ).pushNamed(AppRoutes.connectorCatalog),
                        icon: const Icon(Icons.add),
                        label: const Text('Add Tool'),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    children: _filters
                        .map(
                          (filter) => Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: ChoiceChip(
                              label: Text(filter),
                              selected: _filter == filter,
                              onSelected: (_) =>
                                  setState(() => _filter = filter),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ),
              if (showTools) ...[
                SliverToBoxAdapter(
                  child: _sectionHeader(context, 'API tools', api.length),
                ),
                if (_filter == 'All' || _filter == 'API')
                  _toolSliver(
                    api,
                    'No API connector tools installed.',
                    Icons.api_outlined,
                  ),
                if (_filter == 'All' || _filter == 'Builtin') ...[
                  SliverToBoxAdapter(
                    child: _sectionHeader(
                      context,
                      'Built-in tools',
                      builtins.length,
                    ),
                  ),
                  _toolSliver(
                    builtins,
                    'No built-in tools are registered.',
                    Icons.build_outlined,
                  ),
                ],
              ],
              if (showMcp) ...[
                SliverToBoxAdapter(
                  child: _sectionHeader(
                    context,
                    'MCP tools',
                    mcp.fold<int>(0, (n, s) => n + s.tools.length),
                  ),
                ),
                if (mcp.isEmpty)
                  const SliverToBoxAdapter(
                    child: Card(
                      child: ListTile(
                        leading: Icon(Icons.hub_outlined),
                        title: Text('No enabled MCP connections'),
                        subtitle: Text(
                          'Add an MCP connector from the marketplace to discover tools.',
                        ),
                      ),
                    ),
                  )
                else
                  SliverList.separated(
                    itemCount: mcp.length,
                    itemBuilder: (context, index) =>
                        _mcpCard(context, mcp[index]),
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                  ),
              ],
              if (state.error != null)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Card(
                      child: ListTile(
                        leading: Icon(
                          Icons.error_outline,
                          color: Theme.of(context).colorScheme.error,
                        ),
                        title: const Text('Some tools could not be loaded'),
                        subtitle: Text(state.error!),
                      ),
                    ),
                  ),
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 32)),
            ],
          ),
        );
      },
    ),
  );
  Widget _sectionHeader(BuildContext context, String title, int count) =>
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            Chip(label: Text('$count')),
          ],
        ),
      );
  Widget _toolSliver(List<Tool> tools, String empty, IconData icon) {
    if (tools.isEmpty) {
      return SliverToBoxAdapter(
        child: Card(
          child: ListTile(leading: Icon(icon), title: Text(empty)),
        ),
      );
    }
    return SliverList.separated(
      itemCount: tools.length,
      itemBuilder: (context, index) {
        final tool = tools[index];
        return Card(
          child: ListTile(
            leading: Icon(icon),
            title: Text(tool.name),
            subtitle: Text(
              tool.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: Chip(
              label: Text(tool is ApiConnectorTool ? 'API' : 'Builtin'),
            ),
          ),
        );
      },
      separatorBuilder: (_, __) => const SizedBox(height: 6),
    );
  }

  Widget _mcpCard(BuildContext context, McpServerToolsState server) {
    final failed = server.error != null;
    return Card(
      child: ExpansionTile(
        leading: Icon(
          failed ? Icons.error_outline : Icons.hub_outlined,
          color: failed ? Theme.of(context).colorScheme.error : null,
        ),
        title: Text(server.server.name),
        subtitle: Text(
          failed ? server.error! : '${server.tools.length} tools discovered',
        ),
        children: [
          if (failed)
            ListTile(
              title: const Text('Unable to discover tools'),
              subtitle: Text(server.error!),
            )
          else if (server.tools.isEmpty)
            const ListTile(title: Text('No tools discovered'))
          else
            ...server.tools.map(
              (McpTool tool) => ListTile(
                dense: true,
                contentPadding: const EdgeInsets.only(left: 72, right: 16),
                leading: const Icon(Icons.build_circle_outlined),
                title: Text(tool.name),
                subtitle: Text(tool.description),
              ),
            ),
        ],
      ),
    );
  }
}
