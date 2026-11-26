import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:imrabo/core/di/locator.dart';
import 'package:imrabo/core/widgets/app_toaster.dart';
import 'package:imrabo/features/mcp/data/models/mcp_server.dart';
import 'package:imrabo/features/mcp/presentation/bloc/mcp_bloc.dart';
import 'package:imrabo/features/mcp/presentation/bloc/mcp_event.dart';
import 'package:imrabo/features/mcp/presentation/bloc/mcp_state.dart';
import 'package:imrabo/features/mcp/presentation/widgets/mcp_server_card_widget.dart';
import 'package:imrabo/features/mcp/presentation/widgets/mcp_server_form_dialog.dart';

class McpServersView extends StatefulWidget {
  const McpServersView();

  @override
  State<McpServersView> createState() => McpServersViewState();
}

class McpServersViewState extends State<McpServersView> {
  @override
  void initState() {
    super.initState();
    locator<McpBloc>()..add(const McpServersLoadRequested());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('MCP Servers')),

      body: BlocConsumer<McpBloc, McpState>(
        listener: (context, state) {
          if (state.status == McpStatus.failure && state.errorMessage != null) {
            AppToast.error(context, state.errorMessage!);
          }

          if (state.status == McpStatus.success) {
            final result = state.toolResult;

            if (result != null && result.success) {
              AppToast.success(context, 'MCP tool executed successfully.');
            }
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
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No MCP servers configured.\n'
                  'Add a remote Streamable HTTP server to expose its tools in chat.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 96),
            itemCount: state.servers.length,
            itemBuilder: (context, index) {
              final server = state.servers[index];
              return McpServerCard(server: server);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addServer(context),
        icon: const Icon(Icons.add),
        label: const Text('Add server'),
      ),
    );
  }

  Future<void> _addServer(BuildContext context) async {
    final formKey = GlobalKey<FormState>();

    String name = '';
    String url = '';
    String token = '';
    bool obscureToken = true;

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return McpServerFormDialog(
              formKey: formKey,

              name: name,
              url: url,
              token: token,

              obscureToken: obscureToken,

              onNameChanged: (value) {
                name = value;
              },

              onUrlChanged: (value) {
                url = value;
              },

              onTokenChanged: (value) {
                token = value;
              },

              onToggleTokenVisibility: () {
                setState(() {
                  obscureToken = !obscureToken;
                });
              },

              nameValidator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter a server name.';
                }

                return null;
              },

              urlValidator: (value) {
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
              },

              onCancel: () {
                Navigator.of(dialogContext).pop(false);
              },

              onSave: () {
                if (!formKey.currentState!.validate()) {
                  return;
                }

                Navigator.of(dialogContext).pop(true);
              },
            );
          },
        );
      },
    );

    if (!context.mounted || result != true) {
      return;
    }

    final bloc = context.read<McpBloc>();
    bloc.add(
      McpServerCreateRequested(name: name.trim(), url: url.trim()),
    );

    // The create event persists the server and exposes its generated ID.
    // Store credentials only after that event has completed successfully.
    await bloc.stream.firstWhere(
      (state) =>
          state.status == McpStatus.success ||
          state.status == McpStatus.failure,
    );
    if (!context.mounted) return;

    McpServerConfig? createdServer;
    for (final server in bloc.state.servers) {
      if (server.id == bloc.state.selectedServerId) {
        createdServer = server;
        break;
      }
    }
    if (createdServer == null) return;

    if (token.trim().isNotEmpty) {
      bloc.add(
        McpServerTokenSetRequested(
          serverId: createdServer.id,
          token: token.trim(),
        ),
      );
    }
  }
}
