import 'package:flutter/material.dart';
import 'package:imrabo/core/di/locator.dart';
import 'package:imrabo/core/widgets/help_app_bar_action.dart';
import 'package:imrabo/features/connectors/presentation/connector_detail_screen.dart';
import 'package:imrabo/features/connectors/runtime/connector_install_service.dart';
import 'package:imrabo/features/mcp/data/models/connector_catalog_entry.dart';

class ConnectorCatalogScreen extends StatefulWidget {
  const ConnectorCatalogScreen({super.key});
  @override
  State<ConnectorCatalogScreen> createState() => _ConnectorCatalogScreenState();
}

class _ConnectorCatalogScreenState extends State<ConnectorCatalogScreen> {
  late final ConnectorInstallService _service;
  late Future<List<ConnectorCatalogEntry>> _catalog;
  late Future<List<InstalledConnector>> _installed;
  String _filter = 'All';
  final _filters = const [
    'All',
    'MCP',
    'API',
    'Builtin',
    'Installed',
    'Available',
    'Updates',
  ];
  @override
  void initState() {
    super.initState();
    _service = locator<ConnectorInstallService>();
    _reload();
  }

  void _reload() {
    _catalog = _service.getCatalog();
    _installed = _service.installed();
  }

  Future<void> _refresh() async {
    setState(_reload);
    await Future.wait([_catalog, _installed]);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Connectors'),
      actions: [
        const HelpAppBarAction(),
        IconButton(
          onPressed: () => setState(_reload),
          icon: const Icon(Icons.refresh),
          tooltip: 'Refresh',
        ),
      ],
    ),
    body: FutureBuilder<List<ConnectorCatalogEntry>>(
      future: _catalog,
      builder: (context, catalog) {
        if (catalog.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (catalog.hasError) return _error(catalog.error.toString());
        return FutureBuilder<List<InstalledConnector>>(
          future: _installed,
          builder: (context, installed) {
            if (installed.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (installed.hasError) return _error(installed.error.toString());
            final installedById = {
              for (final item in installed.data ?? const <InstalledConnector>[])
                item.id: item,
            };
            final entries = (catalog.data ?? const <ConnectorCatalogEntry>[])
                .where((entry) {
                  final item = installedById[entry.id];
                  final type = _type(entry);
                  return switch (_filter) {
                    'MCP' => type == 'mcp',
                    'API' => type == 'api',
                    'Builtin' => type == 'builtin',
                    'Installed' => item != null,
                    'Available' => item == null,
                    'Updates' => item != null && item.version != entry.version,
                    _ => true,
                  };
                })
                .toList();
            return RefreshIndicator(
              onRefresh: _refresh,
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'Install and manage MCP, API and native tool connectors.',
                        style: Theme.of(context).textTheme.bodyMedium,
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
                              (f) => Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                child: ChoiceChip(
                                  label: Text(f),
                                  selected: _filter == f,
                                  onSelected: (_) =>
                                      setState(() => _filter = f),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ),
                  if (entries.isEmpty)
                    const SliverFillRemaining(
                      child: Center(
                        child: Text('No connectors match this filter.'),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.all(16),
                      sliver: SliverList.separated(
                        itemCount: entries.length,
                        itemBuilder: (context, index) {
                          final entry = entries[index];
                          final item = installedById[entry.id];
                          final type = _type(entry);
                          return Card(
                            child: ListTile(
                              leading: CircleAvatar(
                                child: Icon(
                                  type == 'api'
                                      ? Icons.api_outlined
                                      : type == 'builtin'
                                      ? Icons.build_outlined
                                      : Icons.hub_outlined,
                                ),
                              ),
                              title: Text(entry.name),
                              subtitle: Text(
                                entry.description,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Chip(label: Text(type.toUpperCase())),
                                  Text(
                                    item == null ? 'Available' : item.version,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.labelSmall,
                                  ),
                                ],
                              ),
                              onTap: () => _open(entry),
                            ),
                          );
                        },
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    ),
  );
  String _type(ConnectorCatalogEntry entry) => entry.type;
  Widget _error(String message) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.cloud_off_outlined, size: 40),
          const SizedBox(height: 12),
          const Text('Unable to load connectors'),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => setState(_reload),
            child: const Text('Retry'),
          ),
        ],
      ),
    ),
  );
  Future<void> _open(ConnectorCatalogEntry entry) async {
    try {
      final manifest = await _service.getManifest(entry);
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ConnectorDetailScreen(
            entry: entry,
            manifest: manifest,
            installService: _service,
          ),
        ),
      );
      if (mounted) setState(_reload);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not load connector details: $error')),
        );
      }
    }
  }
}
