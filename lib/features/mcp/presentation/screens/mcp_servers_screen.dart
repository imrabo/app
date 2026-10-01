import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:imrabo/core/di/locator.dart';
import 'package:imrabo/features/mcp/data/datasources/mcp_client.dart';
import 'package:imrabo/features/mcp/data/datasources/mcp_local_data_source.dart';
import 'package:imrabo/features/mcp/data/models/mcp_server.dart';

class McpServersScreen extends StatefulWidget {
  const McpServersScreen({super.key});

  @override
  State<McpServersScreen> createState() => _McpServersScreenState();
}

class _McpServersScreenState extends State<McpServersScreen> {
  late final McpLocalDataSource _store;
  List<McpServerConfig> _servers = const [];
  final Set<String> _testing = {};
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _store = locator<McpLocalDataSource>();
    _reload();
  }

  void _reload() {
    try {
      setState(() {
        _servers = _store.getServers();
        _loadError = null;
      });
    } catch (error) {
      setState(() => _loadError = error.toString());
    }
  }

  Future<void> _editServer([McpServerConfig? server]) async {
    final nameController = TextEditingController(text: server?.name ?? '');
    final urlController = TextEditingController(text: server?.url ?? '');
    final tokenController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    var removeSavedToken = false;
    final values = await showDialog<Map<String, String>>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(server == null ? 'Add MCP server' : 'Edit MCP server'),
        content: Form(
          key: formKey,
          child: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Name'),
                    validator: (value) =>
                        value == null || value.trim().isEmpty
                        ? 'Enter a server name.'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: urlController,
                    keyboardType: TextInputType.url,
                    decoration: const InputDecoration(
                      labelText: 'Streamable HTTP endpoint',
                      hintText: 'https://server.example.com/mcp',
                    ),
                    validator: _validateEndpoint,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: tokenController,
                    obscureText: true,
                    onChanged: (_) => removeSavedToken = false,
                    decoration: InputDecoration(
                      labelText: 'Bearer token',
                      hintText: server == null
                          ? 'Optional'
                          : 'Leave blank to keep the saved token',
                    ),
                  ),
                  if (server != null)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: () {
                          removeSavedToken = true;
                          tokenController.clear();
                        },
                        child: const Text('Remove saved token'),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(context, {
                  'name': nameController.text.trim(),
                  'url': urlController.text.trim(),
                  'token': tokenController.text,
                  'removeToken': removeSavedToken.toString(),
                });
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    nameController.dispose();
    urlController.dispose();
    tokenController.dispose();
    if (values == null) return;

    try {
      if (server == null) {
        final created = await _store.createServer(
          name: values['name']!,
          url: values['url']!,
        );
        await _store.setToken(created.id, values['token']!);
      } else {
        await _store.saveServer(
          server.copyWith(name: values['name'], url: values['url']),
        );
        final token = values['token']!;
        if (values['removeToken'] == 'true') {
          await _store.setToken(server.id, '');
        } else if (token.trim().isNotEmpty) {
          await _store.setToken(server.id, token);
        }
      }
      _reload();
    } catch (error) {
      _showMessage('Unable to save MCP server: $error', isError: true);
    }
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

  Future<void> _toggleServer(McpServerConfig server, bool enabled) async {
    try {
      await _store.saveServer(server.copyWith(enabled: enabled));
      _reload();
    } catch (error) {
      _showMessage('Unable to update MCP server: $error', isError: true);
    }
  }

  Future<void> _testServer(McpServerConfig server) async {
    setState(() => _testing.add(server.id));
    McpStreamableHttpClient? client;
    try {
      client = McpStreamableHttpClient(
        dio: locator<Dio>(),
        endpoint: server.url,
        token: await _store.getToken(server.id),
      );
      await client.connect();
      final tools = await client.listTools();
      if (mounted) _showMessage('Connected. Found ${tools.length} tools.');
    } catch (error) {
      if (mounted) _showMessage('Connection failed: $error', isError: true);
    } finally {
      await client?.disconnect();
      if (mounted) setState(() => _testing.remove(server.id));
    }
  }

  Future<void> _deleteServer(McpServerConfig server) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove MCP server?'),
        content: Text('Remove "${server.name}" and its saved token?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await _store.deleteServer(server.id);
      _reload();
    } catch (error) {
      _showMessage('Unable to remove MCP server: $error', isError: true);
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Theme.of(context).colorScheme.error : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('MCP Servers')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _editServer(),
        icon: const Icon(Icons.add),
        label: const Text('Add server'),
      ),
      body: _loadError != null
          ? Center(child: Text('Unable to load MCP servers: $_loadError'))
          : _servers.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No MCP servers configured.\n'
                  'Add a remote Streamable HTTP server to expose its tools in chat.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.only(bottom: 96),
              children: [
                for (final server in _servers)
                  Card(
                    margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                    child: ListTile(
                      leading: const Icon(Icons.hub_outlined),
                      title: Text(server.name),
                      subtitle: Text(
                        '${server.url}\nStreamable HTTP',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      isThreeLine: true,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Switch(
                            value: server.enabled,
                            onChanged: (value) => _toggleServer(server, value),
                          ),
                          PopupMenuButton<String>(
                            onSelected: (action) {
                              switch (action) {
                                case 'test':
                                  _testServer(server);
                                case 'edit':
                                  _editServer(server);
                                case 'delete':
                                  _deleteServer(server);
                              }
                            },
                            itemBuilder: (context) => [
                              PopupMenuItem(
                                value: 'test',
                                child: Row(
                                  children: [
                                    const Icon(Icons.network_check),
                                    const SizedBox(width: 12),
                                    Text(
                                      _testing.contains(server.id)
                                          ? 'Testing...'
                                          : 'Test connection',
                                    ),
                                  ],
                                ),
                              ),
                              const PopupMenuItem(
                                value: 'edit',
                                child: Text('Edit'),
                              ),
                              const PopupMenuItem(
                                value: 'delete',
                                child: Text('Remove'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}