import 'package:flutter/material.dart';
import 'package:imrabo/core/theme/app_icons.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:imrabo/core/widgets/app_toaster.dart';
import 'package:imrabo/core/widgets/help_app_bar_action.dart';
import 'package:imrabo/features/mcp/data/models/mcp_server.dart';
import 'package:imrabo/features/mcp/presentation/bloc/mcp_bloc.dart';
import 'package:imrabo/features/mcp/presentation/bloc/mcp_event.dart';
import 'package:imrabo/features/mcp/presentation/bloc/mcp_state.dart';
import 'package:imrabo/features/mcp/presentation/screens/mcp_server_form_screen.dart';
import 'package:imrabo/features/mcp/presentation/widgets/mcp_server_card_widget.dart';
import 'package:imrabo/routes.dart';

class McpServersView extends StatefulWidget {
  const McpServersView({super.key});

  @override
  State<McpServersView> createState() => McpServersViewState();
}

class McpServersViewState extends State<McpServersView> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<McpBloc>().add(const McpServersLoadRequested());
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MCP Connections'),
        actions: [
          const HelpAppBarAction(),
          IconButton(
            tooltip: 'Connector marketplace',
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.connectorCatalog),
            icon: const Icon(AppIcons.storefrontOutlined),
          ),
        ],
      ),

      body: BlocConsumer<McpBloc, McpState>(
        listener: (context, state) {
          if (state.status == McpStatus.failure && state.errorMessage != null) {
            AppToast.error(context, state.errorMessage!);
          }

          if (state.status == McpStatus.success &&
              state.toolResult?.success == true) {
            AppToast.success(context, 'MCP tool executed successfully.');
          }

          if (state.status == McpStatus.connected) {
            AppToast.success(context, 'Connected to MCP server.');
          }
        },

        builder: (context, state) {
          if (state.status == McpStatus.loading && state.servers.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.servers.isEmpty) {
            return _buildEmptyState();
          }

          return RefreshIndicator(
            onRefresh: () async {
              context.read<McpBloc>().add(const McpServersLoadRequested());

              await context.read<McpBloc>().stream.firstWhere(
                (state) =>
                    state.status == McpStatus.loaded ||
                    state.status == McpStatus.failure,
              );
            },
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
              itemCount: state.servers.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final server = state.servers[index];

                return _buildServerCard(server);
              },
            ),
          );
        },
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addServer,
        icon: const Icon(AppAppIcons.add),
        label: const Text('Add connection'),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              AppIcons.hub,
              size: 52,
              color: Theme.of(context).colorScheme.secondary,
            ),
            const SizedBox(height: 16),
            Text(
              'No MCP connections',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Connect a remote MCP server to make its tools '
              'available to your agent.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _addServer,
              icon: const Icon(AppAppIcons.add),
              label: const Text('Add connection'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildServerCard(McpServerConfig server) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => _openServerDetails(server),
      child: McpServerCard(server: server),
    );
  }

  void _openServerDetails(McpServerConfig server) {
    Navigator.of(
      context,
    ).pushNamed(AppRoutes.mcpServersDetails, arguments: server.id);
  }

  // ---------------------------------------------------------------------------
  // Add MCP connection using a dedicated screen
  // ---------------------------------------------------------------------------

  Future<void> _addServer() async {
    final result = await Navigator.of(context).push<Map<String, String>>(
      MaterialPageRoute(builder: (_) => const McpServerFormScreen()),
    );
    if (!mounted || result == null) return;
    await _createServer(
      name: result['name'] ?? '',
      url: result['url'] ?? '',
      token: result['token'] ?? '',
    );
  }

  // ---------------------------------------------------------------------------
  // Create server and optionally save token
  // ---------------------------------------------------------------------------

  Future<void> _createServer({
    required String name,
    required String url,
    required String token,
  }) async {
    final bloc = context.read<McpBloc>();

    // Subscribe before dispatching the event.
    final completion = bloc.stream.firstWhere(
      (state) =>
          state.status == McpStatus.success ||
          state.status == McpStatus.failure,
    );

    bloc.add(McpServerCreateRequested(name: name, url: url));

    final result = await completion;

    if (!mounted || result.status == McpStatus.failure) return;

    final serverId = result.selectedServerId;

    if (serverId == null) return;

    if (token.isNotEmpty) {
      final tokenCompletion = bloc.stream.firstWhere(
        (state) =>
            state.status == McpStatus.success ||
            state.status == McpStatus.failure,
      );

      bloc.add(McpServerTokenSetRequested(serverId: serverId, token: token));

      await tokenCompletion;
    }
  }
}
