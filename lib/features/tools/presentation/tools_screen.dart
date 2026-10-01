import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:imrabo/core/di/locator.dart';
import 'package:imrabo/features/mcp/data/datasources/mcp_client.dart';
import 'package:imrabo/features/mcp/data/datasources/mcp_local_data_source.dart';
import 'package:imrabo/features/mcp/data/models/mcp_server.dart';
import 'package:imrabo/features/mcp/data/models/mcp_tool.dart';
import 'package:imrabo/features/tools/config/tool_registry.dart';

class ToolsScreen extends StatefulWidget {
  const ToolsScreen({super.key});

  @override
  State<ToolsScreen> createState() => _ToolsScreenState();
}

class _ToolsScreenState extends State<ToolsScreen> {
  late Future<List<_McpServerTools>> _mcpTools;

  @override
  void initState() {
    super.initState();
    _mcpTools = _loadMcpTools();
  }

  Future<List<_McpServerTools>> _loadMcpTools() async {
    final store = locator<McpLocalDataSource>();
    final servers = store.getServers().where((server) => server.enabled);
    final results = <_McpServerTools>[];
    for (final server in servers) {
      McpStreamableHttpClient? client;
      try {
        client = McpStreamableHttpClient(
          dio: locator<Dio>(),
          endpoint: server.url,
          token: await store.getToken(server.id),
        );
        await client.connect();
        results.add(_McpServerTools(server: server, tools: await client.listTools()));
      } catch (error) {
        results.add(_McpServerTools(server: server, error: error.toString()));
      } finally {
        await client?.disconnect();
      }
    }
    return results;
  }

  @override
  Widget build(BuildContext context) {
    final tools = locator<ToolRegistry>().all;
    final mcpServers = locator<McpLocalDataSource>().getServers();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tools'),
        actions: [
          IconButton(
            tooltip: 'Refresh MCP tools',
            onPressed: () => setState(() => _mcpTools = _loadMcpTools()),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Built-in tools', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          if (tools.isEmpty)
            const Card(
              child: ListTile(title: Text('No built-in tools are registered.')),
            )
          else
            for (final tool in tools)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.build_outlined),
                  title: Text(tool.name),
                  subtitle: Text(tool.description),
                  trailing: const Chip(label: Text('Built-in')),
                ),
              ),
          const SizedBox(height: 24),
          Text('MCP tools', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.hub_outlined),
              title: Text(
                '${mcpServers.where((server) => server.enabled).length} enabled servers',
              ),
              subtitle: const Text('Enabled remote MCP servers and discovered tools.'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).pushNamed('/mcp-servers'),
            ),
          ),
          if (mcpServers.where((server) => server.enabled).isEmpty)
            const Card(
              child: ListTile(
                title: Text('No enabled MCP servers.'),
                subtitle: Text('Add or enable a server to discover its tools.'),
              ),
            )
          else
            FutureBuilder<List<_McpServerTools>>(
              future: _mcpTools,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                if (snapshot.hasError) {
                  return Card(
                    child: ListTile(
                      leading: Icon(
                        Icons.error_outline,
                        color: Theme.of(context).colorScheme.error,
                      ),
                      title: const Text('Unable to discover MCP tools'),
                      subtitle: Text('${snapshot.error}'),
                    ),
                  );
                }
                final discovered = snapshot.data ?? const [];
                if (discovered.every((item) => item.tools.isEmpty) &&
                    discovered.every((item) => item.error == null)) {
                  return const Card(
                    child: ListTile(title: Text('No tools were returned by the enabled servers.')),
                  );
                }
                return Column(
                  children: [
                    for (final item in discovered)
                      Card(
                        child: Column(
                          children: [
                            ListTile(
                              leading: Icon(
                                item.error == null
                                    ? Icons.hub_outlined
                                    : Icons.error_outline,
                              ),
                              title: Text(item.server.name),
                              subtitle: Text(
                                item.error ?? '${item.tools.length} tools discovered',
                              ),
                            ),
                            for (final tool in item.tools)
                              ListTile(
                                dense: true,
                                leading: const Icon(Icons.build_circle_outlined),
                                title: Text(tool.name),
                                subtitle: Text(tool.description),
                              ),
                          ],
                        ),
                      ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}

class _McpServerTools {
  final McpServerConfig server;
  final List<McpTool> tools;
  final String? error;

  const _McpServerTools({
    required this.server,
    this.tools = const [],
    this.error,
  });
}
