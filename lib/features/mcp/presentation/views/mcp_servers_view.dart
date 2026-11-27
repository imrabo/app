import 'package:flutter/material.dart';
import 'package:imrabo/core/widgets/help_app_bar_action.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:imrabo/core/widgets/app_toaster.dart';
import 'package:imrabo/features/mcp/data/models/mcp_server.dart';
import 'package:imrabo/features/mcp/presentation/bloc/mcp_bloc.dart';
import 'package:imrabo/features/mcp/presentation/bloc/mcp_event.dart';
import 'package:imrabo/features/mcp/presentation/bloc/mcp_state.dart';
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
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.connectorCatalog),
            icon: const Icon(Icons.storefront_outlined),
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
        icon: const Icon(Icons.add),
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
              Icons.hub_outlined,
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
              icon: const Icon(Icons.add),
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
  // Add MCP connection using bottom sheet
  // ---------------------------------------------------------------------------

  Future<void> _addServer() async {
    final nameController = TextEditingController();
    final urlController = TextEditingController();
    final tokenController = TextEditingController();

    final formKey = GlobalKey<FormState>();

    bool obscureToken = true;

    try {
      final result = await showModalBottomSheet<bool>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        builder: (sheetContext) {
          return StatefulBuilder(
            builder: (context, setSheetState) {
              return Padding(
                padding: EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 8,
                  bottom: MediaQuery.of(context).viewInsets.bottom + 20,
                ),
                child: Form(
                  key: formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Add MCP connection',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),

                        const SizedBox(height: 8),

                        Text(
                          'Connect to a remote Streamable HTTP MCP server.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),

                        const SizedBox(height: 24),

                        TextFormField(
                          controller: nameController,
                          decoration: const InputDecoration(
                            labelText: 'Connection name',
                            hintText: 'e.g. GitHub',
                            prefixIcon: Icon(Icons.hub_outlined),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Enter a connection name.';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 16),

                        TextFormField(
                          controller: urlController,
                          keyboardType: TextInputType.url,
                          decoration: const InputDecoration(
                            labelText: 'Server endpoint',
                            hintText: 'https://example.com/mcp',
                            prefixIcon: Icon(Icons.link),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            final endpoint = Uri.tryParse(value?.trim() ?? '');

                            if (endpoint == null ||
                                !endpoint.hasAuthority ||
                                endpoint.host.isEmpty ||
                                !{'http', 'https'}.contains(endpoint.scheme) ||
                                endpoint.userInfo.isNotEmpty ||
                                endpoint.hasQuery ||
                                endpoint.hasFragment) {
                              return 'Enter a valid HTTP(S) endpoint.';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 16),

                        TextFormField(
                          controller: tokenController,
                          obscureText: obscureToken,
                          decoration: InputDecoration(
                            labelText: 'Authentication token',
                            hintText: 'Optional',
                            prefixIcon: const Icon(Icons.key_outlined),
                            border: const OutlineInputBorder(),
                            suffixIcon: IconButton(
                              onPressed: () {
                                setSheetState(() {
                                  obscureToken = !obscureToken;
                                });
                              },
                              icon: Icon(
                                obscureToken
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () {
                                  Navigator.pop(sheetContext, false);
                                },
                                child: const Text('Cancel'),
                              ),
                            ),

                            const SizedBox(width: 12),

                            Expanded(
                              child: FilledButton(
                                onPressed: () {
                                  if (!formKey.currentState!.validate()) {
                                    return;
                                  }

                                  Navigator.pop(sheetContext, true);
                                },
                                child: const Text('Add connection'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      );

      if (!mounted || result != true) return;

      await _createServer(
        name: nameController.text.trim(),
        url: urlController.text.trim(),
        token: tokenController.text.trim(),
      );
    } finally {
      nameController.dispose();
      urlController.dispose();
      tokenController.dispose();
    }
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
