// ignore_for_file: use_build_context_synchronously, avoid_dynamic_calls

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:imrabo/core/theme/app_icons.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:imrabo/core/di/locator.dart';
import 'package:imrabo/features/mcp/data/models/mcp_server.dart';
import 'package:imrabo/features/mcp/presentation/bloc/mcp_bloc.dart';
import 'package:imrabo/features/mcp/presentation/bloc/mcp_event.dart';
import 'package:imrabo/features/mcp/presentation/bloc/mcp_state.dart';

class McpDetailView extends StatelessWidget {
  final String serverId;

  const McpDetailView({super.key, required this.serverId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: locator<McpBloc>()..add(McpServersLoadRequested()),
      child: _McpDetailContent(serverId: serverId),
    );
  }
}

class _McpDetailContent extends StatefulWidget {
  final String serverId;

  const _McpDetailContent({required this.serverId});

  @override
  State<_McpDetailContent> createState() => _McpDetailContentState();
}

class _McpDetailContentState extends State<_McpDetailContent> {
  late final TextEditingController _nameController;
  late final TextEditingController _urlController;
  late final TextEditingController _tokenController;

  final _formKey = GlobalKey<FormState>();

  bool _initialized = false;
  bool _obscureToken = true;

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController();
    _urlController = TextEditingController();
    _tokenController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _urlController.dispose();
    _tokenController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<McpBloc, McpState>(
      listener: _onStateChanged,
      builder: (context, state) {
        final server = _findServer(state);

        if (state.status == McpStatus.loading && server == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (server == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('MCP Server')),
            body: const Center(child: Text('MCP server not found.')),
          );
        }

        _initializeForm(server);

        return Scaffold(
          appBar: AppBar(
            title: Text(server.name),
            actions: [
              IconButton(
                tooltip: 'Delete server',
                onPressed: () => _deleteServer(context, server),
                icon: const Icon(AppIcons.deleteOutline),
              ),
            ],
          ),
          body: _buildBody(context, state, server),
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    McpState state,
    McpServerConfig server,
  ) {
    final isSaving = state.status == McpStatus.saving;

    final isConnecting = state.status == McpStatus.connecting;

    final isLoadingTools = state.status == McpStatus.loadingTools;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          _buildStatusCard(context, state, server),
          const SizedBox(height: 16),
          _buildConfigurationCard(context, server, isSaving),
          const SizedBox(height: 16),
          _buildConnectionActions(
            context,
            state,
            server,
            isConnecting,
            isLoadingTools,
          ),
          const SizedBox(height: 16),
          _buildToolsCard(context, state),
        ],
      ),
    );
  }

  Widget _buildStatusCard(
    BuildContext context,
    McpState state,
    McpServerConfig server,
  ) {
    final colorScheme = Theme.of(context).colorScheme;

    final bool connected = state.status == McpStatus.connected;

    final bool loading = state.status == McpStatus.connecting;

    IconData icon;

    if (loading) {
      icon = AppIcons.sync;
    } else if (connected) {
      icon = AppIcons.cloudDoneOutlined;
    } else {
      icon = AppIcons.cloudOffOutlined;
    }

    String statusText;

    if (loading) {
      statusText = 'Connecting...';
    } else if (connected) {
      statusText = 'Connected';
    } else {
      statusText = 'Not connected';
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: colorScheme.surfaceContainerHighest,
              child: Icon(icon),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    server.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    statusText,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            Switch(
              value: server.enabled,
              onChanged: (value) {
                context.read<McpBloc>().add(
                  McpServerEnabledChanged(serverId: server.id, enabled: value),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConfigurationCard(
    BuildContext context,
    McpServerConfig server,
    bool isSaving,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Configuration',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Server name',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter a server name.';
                  }

                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _urlController,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(
                  labelText: 'Endpoint',
                  hintText: 'https://server.example.com/mcp',
                  border: OutlineInputBorder(),
                ),
                validator: _validateEndpoint,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _tokenController,
                obscureText: _obscureToken,
                decoration: InputDecoration(
                  labelText: 'Bearer token',
                  hintText: 'Leave blank to keep the current token',
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        _obscureToken = !_obscureToken;
                      });
                    },
                    icon: Icon(
                      _obscureToken
                          ? AppIcons.visibilityOutlined
                          : AppIcons.visibilityOffOutlined,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _InfoTile(
                      label: 'Transport',
                      value: _transportLabel(server.transport),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _InfoTile(
                      label: 'Status',
                      value: server.enabled ? 'Enabled' : 'Disabled',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: isSaving
                      ? null
                      : () => _saveServer(context, server),
                  icon: isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(AppIcons.saveOutlined),
                  label: Text(isSaving ? 'Saving...' : 'Save changes'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildConnectionActions(
    BuildContext context,
    McpState state,
    McpServerConfig server,
    bool isConnecting,
    bool isLoadingTools,
  ) {
    final isConnected = state.status == McpStatus.connected;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Connection', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              'Test the MCP endpoint and discover the tools exposed by the server.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: isConnecting
                        ? null
                        : () {
                            context.read<McpBloc>().add(
                              McpServerConnectRequested(serverId: server.id),
                            );
                          },
                    icon: isConnecting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(AppIcons.networkCheckOutlined),
                    label: Text(isConnecting ? 'Connecting...' : 'Connect'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: isConnected
                        ? () {
                            context.read<McpBloc>().add(
                              McpServerDisconnectRequested(serverId: server.id),
                            );
                          }
                        : null,
                    icon: const Icon(AppIcons.linkOffOutlined),
                    label: const Text('Disconnect'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: isLoadingTools
                    ? null
                    : () {
                        context.read<McpBloc>().add(
                          McpToolsLoadRequested(serverId: server.id),
                        );
                      },
                icon: isLoadingTools
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(AppIcons.buildOutlined),
                label: Text(isLoadingTools ? 'Loading tools...' : 'Load tools'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToolsCard(BuildContext context, McpState state) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('Tools', style: Theme.of(context).textTheme.titleMedium),
                const Spacer(),
                if (state.tools.isNotEmpty)
                  Chip(label: Text('${state.tools.length}')),
              ],
            ),
            const SizedBox(height: 12),
            if (state.tools.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(child: Text('No tools loaded.')),
              )
            else
              for (final tool in state.tools) _buildToolTile(context, tool),
          ],
        ),
      ),
    );
  }

  Widget _buildToolTile(BuildContext context, dynamic tool) {
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      leading: const Icon(AppIcons.extensionOutlined),
      title: Text(tool.name),
      subtitle: tool.description.isEmpty
          ? null
          : Text(
              tool.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Input schema',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              SelectableText(
                tool.inputSchema.toString(),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _showToolCallDialog(context, tool),
                  icon: const Icon(AppIcons.playArrowOutlined),
                  label: const Text('Execute tool'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _showToolCallDialog(BuildContext context, dynamic tool) async {
    final argumentsController = TextEditingController(text: '{}');

    try {
      final result = await showDialog<Map<String, dynamic>>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: Text('Execute ${tool.name}'),
            content: SizedBox(
              width: 500,
              child: TextField(
                controller: argumentsController,
                maxLines: 10,
                decoration: const InputDecoration(
                  labelText: 'Arguments',
                  hintText: '{"key": "value"}',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                },
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () {
                  try {
                    final decoded = _parseArguments(argumentsController.text);

                    Navigator.pop(dialogContext, decoded);
                  } catch (error) {
                    ScaffoldMessenger.of(
                      dialogContext,
                    ).showSnackBar(SnackBar(content: Text(error.toString())));
                  }
                },
                child: const Text('Execute'),
              ),
            ],
          );
        },
      );

      if (!mounted || result == null) {
        return;
      }

      context.read<McpBloc>().add(
        McpToolCallRequested(
          serverId: widget.serverId,
          toolName: tool.name,
          arguments: result,
        ),
      );
    } finally {
      argumentsController.dispose();
    }
  }

  Map<String, dynamic> _parseArguments(String value) {
    final trimmed = value.trim();

    if (trimmed.isEmpty) {
      return {};
    }

    final decoded = jsonDecode(trimmed);
    if (decoded is! Map) {
      throw const FormatException(
        'Tool arguments must be a valid JSON object.',
      );
    }

    return Map<String, dynamic>.from(decoded);
  }

  Future<void> _saveServer(BuildContext context, McpServerConfig server) async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final bloc = context.read<McpBloc>();
    final updatedServer = server.copyWith(
      name: _nameController.text.trim(),
      url: _urlController.text.trim(),
    );

    // Serialize these operations. Both events mutate the same BLoC state and
    // dispatching them together can let their completion states race.
    final saveCompletion = bloc.stream.firstWhere(
      (state) =>
          state.status == McpStatus.success ||
          state.status == McpStatus.failure,
    );
    bloc.add(McpServerSaveRequested(server: updatedServer));
    final saveResult = await saveCompletion;

    if (!context.mounted || saveResult.status == McpStatus.failure) {
      return;
    }

    final token = _tokenController.text.trim();
    if (token.isNotEmpty) {
      final tokenCompletion = bloc.stream.firstWhere(
        (state) =>
            state.status == McpStatus.success ||
            state.status == McpStatus.failure,
      );
      bloc.add(McpServerTokenSetRequested(serverId: server.id, token: token));
      final tokenResult = await tokenCompletion;

      if (!context.mounted || tokenResult.status == McpStatus.failure) {
        return;
      }
    }

    if (context.mounted) {
      _tokenController.clear();
    }
  }

  Future<void> _deleteServer(
    BuildContext context,
    McpServerConfig server,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Remove MCP server?'),
          content: Text('Remove "${server.name}" and its saved token?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Remove'),
            ),
          ],
        );
      },
    );

    if (!context.mounted || confirmed != true) {
      return;
    }

    context.read<McpBloc>().add(McpServerDeleteRequested(serverId: server.id));

    Navigator.pop(context);
  }

  void _initializeForm(McpServerConfig server) {
    if (_initialized) {
      return;
    }

    _initialized = true;

    _nameController.text = server.name;
    _urlController.text = server.url;
  }

  McpServerConfig? _findServer(McpState state) {
    for (final server in state.servers) {
      if (server.id == widget.serverId) {
        return server;
      }
    }

    return null;
  }

  String? _validateEndpoint(String? value) {
    final endpoint = Uri.tryParse(value?.trim() ?? '');

    if (endpoint == null ||
        !endpoint.hasAuthority ||
        endpoint.host.isEmpty ||
        !{'http', 'https'}.contains(endpoint.scheme) ||
        endpoint.userInfo.isNotEmpty ||
        endpoint.hasQuery ||
        endpoint.hasFragment) {
      return 'Enter a valid absolute HTTP(S) endpoint.';
    }

    return null;
  }

  String _transportLabel(String transport) {
    switch (transport) {
      case 'streamableHttp':
        return 'Streamable HTTP';

      default:
        return transport;
    }
  }

  void _onStateChanged(BuildContext context, McpState state) {
    if (state.status == McpStatus.failure && state.errorMessage != null) {
      _showMessage(context, state.errorMessage!, isError: true);
    }

    if (state.status == McpStatus.connected) {
      _showMessage(context, 'Connected successfully.');
    }

    if (state.status == McpStatus.success) {
      if (state.toolResult != null) {
        _showMessage(
          context,
          state.toolResult!.success
              ? 'Tool executed successfully.'
              : 'Tool execution failed.',
          isError: !state.toolResult!.success,
        );
      }
    }
  }

  void _showMessage(
    BuildContext context,
    String message, {
    bool isError = false,
  }) {
    if (!context.mounted) {
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? Theme.of(context).colorScheme.error : null,
        ),
      );
  }
}

class _InfoTile extends StatelessWidget {
  final String label;
  final String value;

  const _InfoTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
