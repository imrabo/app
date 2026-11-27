import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

import 'package:imrabo/core/di/locator.dart';
import 'package:imrabo/features/mcp/data/datasources/connector_catalog_data_source.dart';
import 'package:imrabo/features/mcp/data/models/connector_catalog_entry.dart';
import 'package:imrabo/features/mcp/data/models/mcp_server.dart';
import 'package:imrabo/features/mcp/domain/usecases/mcp_usecases.dart';
import 'package:imrabo/features/mcp/presentation/bloc/mcp_bloc.dart';
import 'package:imrabo/features/mcp/presentation/bloc/mcp_event.dart';

class ConnectorCatalogScreen extends StatefulWidget {
  const ConnectorCatalogScreen({super.key});

  @override
  State<ConnectorCatalogScreen> createState() => _ConnectorCatalogScreenState();
}

class _ConnectorCatalogScreenState extends State<ConnectorCatalogScreen> {
  late final ConnectorCatalogDataSource _catalog;
  late Future<List<ConnectorCatalogEntry>> _connectors;

  @override
  void initState() {
    super.initState();
    _catalog = ConnectorCatalogDataSource(dio: locator<Dio>());
    _connectors = _catalog.getConnectors();
  }

  void _reload() => setState(() => _connectors = _catalog.getConnectors());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Connector marketplace'),
        actions: [IconButton(onPressed: _reload, icon: const Icon(Icons.refresh))],
      ),
      body: FutureBuilder<List<ConnectorCatalogEntry>>(
        future: _connectors,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _errorState(snapshot.error.toString());
          }
          final entries = snapshot.data ?? const [];
          if (entries.isEmpty) {
            return const Center(child: Text('No connectors are published yet.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: entries.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) => _connectorCard(entries[index]),
          );
        },
      ),
    );
  }

  Widget _errorState(String message) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.cloud_off_outlined, size: 40),
        const SizedBox(height: 12),
        const Text('Unable to load connector registry'),
        const SizedBox(height: 8),
        Text(message, textAlign: TextAlign.center),
        const SizedBox(height: 16),
        FilledButton(onPressed: _reload, child: const Text('Retry')),
      ]),
    ),
  );

  Widget _connectorCard(ConnectorCatalogEntry entry) => Card(
    child: ListTile(
      leading: const CircleAvatar(child: Icon(Icons.extension_outlined)),
      title: Text(entry.name),
      subtitle: Text(
        [entry.description, entry.category, 'v${entry.version}']
            .where((value) => value.isNotEmpty).join(' • '),
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => _install(entry),
    ),
  );

  Future<void> _install(ConnectorCatalogEntry entry) async {
    try {
      final manifest = await _catalog.getManifest(entry);
      if (manifest.connectorType != 'mcp') {
        throw UnsupportedError('The marketplace installer currently installs MCP connectors. API and builtin definitions are parsed by the connector runtime but are not yet installable from this screen.');
      }
      if (!mounted) return;
      final token = await _requestCredential(manifest);
      if (!mounted || token == null) return;

      final useCases = locator<McpUseCases>();
      final installed = await useCases.getServers();
      final alreadyInstalled = installed.any(
        (server) => server.metadata['catalog'] is Map &&
            (server.metadata['catalog'] as Map)['connectorId'] == manifest.id,
      );
      if (alreadyInstalled) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${manifest.name} is already installed.')),
        );
        return;
      }
      final server = await useCases.createServer(name: manifest.name, url: manifest.endpoint);
      await useCases.saveServer(server.copyWith(metadata: {
        'catalog': {
          'connectorId': manifest.id,
          'version': manifest.version,
          'description': manifest.description,
          'source': ConnectorCatalogDataSource.registryUrl,
        },
      }));
      if (manifest.authType == 'bearer') {
        await useCases.setServerToken(id: server.id, token: token);
      }
      if (!mounted) return;
      locator<McpBloc>().add(const McpServersLoadRequested());
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${manifest.name} added to MCP connections.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not install connector: $error')),
      );
    }
  }

  Future<String?> _requestCredential(ConnectorManifest manifest) async {
    if (manifest.authType == 'none') return '';
    final controller = TextEditingController();
    try {
      return await showDialog<String>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text('Connect ${manifest.name}'),
          content: TextField(
            controller: controller,
            obscureText: true,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Bearer token',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                final value = controller.text.trim();
                if (value.isEmpty) return;
                Navigator.pop(dialogContext, value);
              },
              child: const Text('Add connector'),
            ),
          ],
        ),
      );
    } finally {
      controller.dispose();
    }
  }
}
